"""Offline checks for the IQM, weights, animation channels and actor bindings."""
from pathlib import Path
from struct import unpack_from
from zipfile import ZipFile

def check_brooder(archive):
    data = archive.read('models/brooder/brooder.iqm')
    assert data[:16] == b'INTERQUAKEMODEL\0'
    h = unpack_from('<27I', data, 16)
    assert h[:2] == (2, len(data))
    assert h[5] == 1 and h[13] == h[15] == 5 and h[17] == h[19] == 3

    def name(index):
        return data[h[4]+index:].split(b'\0', 1)[0].decode()

    channels = 0
    for i, bone in enumerate(('root','front','front_jaw','rear','rear_jaw')):
        text, parent = unpack_from('<Ii', data, h[14]+48*i)
        assert name(text) == bone and parent == (-1,0,1,0,3)[i]
        ancestor, mask = unpack_from('<iI', data, h[16]+88*i)
        assert ancestor == parent
        channels += bin(mask).count('1')
    assert channels == h[20] and h[21]+6*channels <= h[22]
    frames = [data[h[21]+2*i*channels:h[21]+2*(i+1)*channels] for i in range(3)]
    assert len(set(frames)) == 3
    for i, clip in enumerate(('idle','shout','lay')):
        text, start, count = unpack_from('<3I', data, h[18]+20*i)
        assert name(text) == clip and (start,count) == (i,1)
    arrays = {}
    for i in range(h[7]):
        kind, _, fmt, size, offset = unpack_from('<5I', data, h[9]+20*i)
        arrays[kind] = offset
        if kind in (4,5):
            assert (fmt,size) == (1,4)
    for i in range(h[8]):
        assert max(unpack_from('4B',data,arrays[4]+4*i)) < h[13]
        assert sum(unpack_from('4B',data,arrays[5]+4*i)) == 255
    assert max(unpack_from('<%dI' % (3*h[10]),data,h[11])) < h[8]
    defs = archive.read('MODELDEF').decode()
    for actor in ('TAABrooder','LabBrooder'):
        block = defs.split('Model '+actor+'\n')[1].split('}')[0]
        for i, letter in enumerate('ABC'):
            assert f'FrameIndex PAIN {letter} 0 {i}' in block
    assert b'grAb' in archive.read('sprites/BDSHA0.png')
    for skin in ('skin.jpg','normal.jpg','ao.png','rough.png','metal.png'):
        assert archive.read('models/brooder/'+skin)
    assert b'actors/brooder.zs' in archive.read('ZSCRIPT')
    assert archive.read('actors/brooder.zs').count(b' replaces ') == 2

if __name__ == '__main__':
    for package in ('Tribute-to-Andras','TTA-Monsters'):
        with ZipFile(Path(__file__).resolve().parents[1]/'dist'/(package+'.pk3')) as archive:
            check_brooder(archive)
            print(package, 'Brooder checks passed')
