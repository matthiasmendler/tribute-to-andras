"""Violet Vault Resonance / Petal Storm at Terminal Velocity.
Run with Python 3.9+ to write the self-contained GM score for TESTMAP.
Time is measured in sixteenths. Melody digits are minor scale degrees
(0 = tonic, a = 10). Dots sustain, dashes rest, X is the leading tone.
"""
from pathlib import Path
from struct import pack
from random import Random

rng = Random(901)
# Name, GM program (zero based), level, pan, reverb, chorus
band = [
    ('Sunburst trumpet', 56, 95, 59, 31, 8),
    ('Glass piano', 0, 92, 82, 35, 9),
    ('Violet saw', 81, 77, 70, 24, 14),
    ('Fret attack', 34, 100, 64, 4, 0),
    ('Left wing', 30, 65, 24, 12, 4),
    ('Right wing', 29, 65, 103, 13, 5),
    ('Silk', 48, 73, 48, 43, 12),
    ('Crossfire', 45, 80, 94, 30, 0),
    ('Afterimage', 80, 58, 31, 24, 4),
    ('Kit', 0, 97, 64, 12, 0),
    ('Cathedral', 52, 65, 74, 52, 6),
    ('Orbit', 10, 59, 98, 43, 9),
    ('Flute', 73, 87, 42, 34, 7),
    ('Impact', 61, 80, 66, 27, 8),
    ('Timpani', 47, 86, 51, 30, 0),
    ('Comet tail', 46, 75, 38, 42, 8),
]
tracks = [[] for _ in range(17)]


def vlq(n):
    out = [n & 127]
    while n > 127:
        n >>= 7
        out.insert(0, 128 | (n & 127))
    return bytes(out)


def event(c, t, data, priority=1):
    tracks[c+1].append((round(t*120), priority, bytes(data)))


def meta(c, t, kind, data):
    event(c, t, bytes([255, kind])+vlq(len(data))+data)


def cc(c, t, k, v):
    event(c, t, [176+c, k, v])


def bend(c, t, value):
    v = 8192+value
    event(c, t, [224+c, v & 127, v >> 7])


def hit(c, t, pitch, length, velocity):
    assert 0 < pitch < 128 and length > 0
    event(c, t, [144+c, pitch, min(127, velocity+rng.randint(-3, 3))], 2)
    event(c, t+length, [128+c, pitch, 0], 0)


meta(-1, 0, 3, b'Petal Storm at Terminal Velocity')
meta(-1, 0, 88, bytes([4, 2, 24, 8]))
for i, (name, prog, vol, pan, rev, chorus) in enumerate(band):
    meta(i, 0, 3, name.encode())
    if i != 9:
        event(i, 0, [192+i, prog])
    for ctrl, val in [(7, vol), (10, pan), (91, rev), (93, chorus), (11, 120), (1, 0)]:
        cc(i, 0, ctrl, val)
    bend(i, 0, 0)

# Two-bar calls and answers. Each stanza uses four pairs.
lines = {
 'A': '4.7.6.4.2..34.1. 2...0..12.4.6...',
 'B': '7..69.7.4..2-34. 6.5.3..12...1...',
 'C': '2.4.7...9..87.6. 4...-2467.6.4...',
 'D': '5..43.2.1.3.5.7. 6...4...X.1.4.X.',
 'E': '7.....6.7.9..b.a 9...7..64...2.4.',
 'F': '5...7...a..97.5. 6.7.8..64.....--',
 'G': '9..87.4.7...6.4. 3..24.5.7.8.9...',
 'H': 'a.9.7...5..43.2. 1...4..6X...-124',
 'I': '-02.4..2-46.7..4 -35.6..3-12.4..1',
 'J': '0.0.-2.4-7..6.4. 3.3.-5.7-8..7.5.',
 'K': '4321-0124.7.4.2. 6543-2346.8.6.3.',
 'L': '7.4.2.0.1.3.5.8. 4..1X..14...----',
 'M': '2.......4...7... 6.....4.3...1...',
 'N': '0...2..34....... -1.23...5...7...',
 'O': '9.......8..76... 5...3...2.....10',
 'P': '1.....3.5...3... 4.......X...-124',
 'Q': '7.9a9.7.4.67-4.2 3.57-3.1-1.34.6.',
 'R': '789a9.7.67.4-2.4 56787.5.34.2-0.1',
 'S': '4..7-9..b.a.9.7. 6..4-6..8.7.6.4.',
 'T': '5.7.9a975.3.1.3. 4.1.X.4.8..X-124',
 'U': '0..2-4..7..4-2.. 1..3-5..8..5-3..',
 'V': '2..4-6..9.7.6.4. 3..5-7..a.8.7.5.',
 'W': '9...-7.64..24.7. 8...-6.53..13.6.',
 'Y': '7.6.4.2.0..12.3. 4...1.X.4...-124',
}
# Minor i, ii diminished, III, iv, v, VI, VII, V, secondary dominants
changes = [
 '56003547 56203517 05623567 56203517',
 '05630517 03651477 05361457 05623517',
 '56203567 56203517 36502567 56203517',
 '00350067 03560017 00560356 33561577',
 '03562367 56203517 03562567 33561577',
 '35602567 35603517 56203567 56201577',
 '02653567 03653517 05623567 56203517',
 '00665537 00335567 02653567 33561577',
]
# scene, tonic MIDI, tempo, changes, melody, rhythm, solo voice, intensity
scenes = [
 ('Safety off', 62,192,0,'ABCDIJBLABGDEFGH','rock',0,3),
 ('Violet needles',62,196,1,'IJKLUJVLKIRLABCD','break',2,3),
 ('Thousand petal ascent',62,196,2,'EFGHWFGHEBSHQRGT','rush',0,4),
 ('Horn first',62,202,3,'UUVLIJKLUJVYQKST','metal',2,4),
 ('Lanterns underwater',65,176,4,'MNOPMBNDWNOPEFGH','half',12,1),
 ('Mirror corridor',65,192,5,'UVWYIJVLUWGYQRSY','waltz',1,3),
 ('Overpressure',65,202,6,'QRSTRKQLQRGTEFGH','rush',2,4),
 ('Zero gravity',65,196,7,'MIKPMNKLUVWYABCD','break',12,2),
 ('Black sun rising',60,188,3,'UJVLUVWYIJSLQRGT','metal',0,3),
 ('Bullet ballet',60,198,4,'WFGHQRGTWBOYEFGH','waltz',12,3),
 ('Shards in orbit',60,204,1,'KIRLQKSTIJSYABGT','break',1,4),
 ('Bell at the bottom',62,172,7,'MNOPMNOYABNDEFGH','half',1,1),
 ('Second ignition',62,196,6,'ABCDUJVYABGDEBGT','rock',0,3),
 ('All patterns at once',62,206,5,'QRSYIJKLQBSTQRGT','metal',2,4),
 ('Sky beyond the vault',64,202,2,'EFGHEBSHWFGTQRGT','rush',0,4),
 ('One last impossible dodge',64,204,0,'ABQDEFGHQRSYEFGT','rush',0,4),
]
scale = [0,2,3,5,7,8,10]


def degree(n):
    return key + 12*(n//7) + scale[n%7]


def tune(line, voice, offset):
    i = 0
    while i < 16:
        symbol = line[i]
        j = i+1
        while j < 16 and line[j] == '.':
            j += 1
        if symbol != '-':
            p = key-1 if symbol == 'X' else degree(int(symbol, 16))
            if chord == '7' and p % 12 == (key+10)%12:
                p += 1
            t = start+i
            length = j-i
            if length >= 3 and all((p-n)%12 not in (0,2,5,9) for n in steps[:3]):
                p = min((n+k for n in steps for k in (-12,0,12,24)),key=lambda n:abs(n-p))
            vel = 87 + (10 if i%4 == 0 else 0) + (5 if length >= 3 else 0)
            if voice in (0, 2) and length >= 3:
                bend(voice,t,-1550)
                bend(voice,t+.16,-580)
                bend(voice,t+.32,0)
                cc(voice,t+1.6,1,32)
                cc(voice,t+length-.12,1,0)
            hit(voice,t,p+offset,length-.13,vel)
            if power >= 4 and length >= 2:
                hit(2 if voice != 2 else 0,t+.05,p-12,length-.22,vel-15)
            if length >= 4 and power >= 2 and i <= 12:
                hit(8,t+3,p,0.82,61)
            if power >= 3 and b%8 >= 4 and voice != 12 and symbol != "X" and length >= 2:
                harmony = degree(int(symbol,16)-2)
                if chord == '7' and (harmony-key)%12 == 10:
                    harmony += 1
                hit(12,t,harmony,length-.2,vel-9)
        i = j


for s,(scene,key,bpm,seq,melody,style,solo,intensity) in enumerate(scenes):
    meta(-1,s*512,6,scene.encode())
    meta(-1,s*512,81,round(60000000/bpm).to_bytes(3,'big'))
    for b,chord in enumerate(changes[seq].replace(' ','')):
        start = s*512+b*16
        if s == 15 and b >= 24:
            key = 62
        power = min(4,intensity+b//12) if style == 'half' else intensity
        if style != 'half' and 16 <= b < 20:
            power -= 1
        voice = solo if b//8 != 1 else {0:2,2:0,1:12,12:1}[solo]
        line = lines[melody[b//2]].split()[b%2]
        assert len(line) == 16, line
        d = int(chord)
        steps = [degree(d+k) for k in (0,2,4,6)] if d < 7 else [key+k for k in (7,11,14,17)]
        tune(line,voice,0)
        root = steps[0]-24
        fifth = steps[2]-24
        pad = sorted((p-key+6)%12+key-18 for p in steps)
        # Bowed swells, answering choir, brass punctuation
        for t,v in [(0,83),(4,95),(9,109),(14,96)]:
            cc(6,start+t,11,v)
        if style != 'metal' or b%8 >= 4:
            for p in pad:
                hit(6,start,p,15.8,72+power*4)
        if style == 'half' or b >= 24 or s == 14:
            for p in pad[:3]:
                hit(10,start,p+12,15.6,74)
        if power >= 3:
            for off in ([0,6,12] if b%4 == 0 else [10,14] if b%4 == 2 else []):
                for p in pad[:3]:
                    hit(13,start+off,p+12,1.42,85)
        # Bass and clipped stereo power chords
        riff = {'rock':[0,2,3,6,8,10,12,14], 'rush':list(range(0,16,2)),
                'metal':[0,1,3,6,7,8,10,11,14], 'break':[0,3,6,8,11,14],
                'half':[0,6,10], 'waltz':[0,3,6,8,11,14]}[style]
        if b%4 == 3:
            riff = [x for x in riff if x < 12]+[12,14,15]
        for j,x in enumerate(riff):
            gap = (riff+[16])[j+1]-x
            note = root + (12 if x in (3,10,15) else fifth-root if x in (6,14) else 0)
            hit(3,start+x,note,gap*.84,104 if x%4 == 0 else 89)
            if power >= 3 and (style == 'metal' or x in [0,6,8,12,14]):
                for c in [4,5]:
                    for p in [root+12,fifth+12]:
                        hit(c,start+x+(c-4)*.06,p,gap*.74,89 if x%4 == 0 else 75)
        # Rotating arpeggios, triplet harp and bells
        arp = steps + [p+12 for p in steps]
        pattern = [[0,2,4,1,3,5,2,4],[4,2,0,1,2,4,5,3],[0,1,2,4,5,4,2,1]][(s+b//4)%3]
        cc(8,start,10,[24,43,78,101,101,78,43,24][b%8])
        for i in range(16):
            if power < 2 and i%2: continue
            p = arp[pattern[i%8]]
            if voice != 1 and (style != 'waltz' or i%2 == 0):
                hit(1,start+i,p-12,.86,74 if i%4 else 87)
            if power >= 2 and i%4 in (1,3):
                hit(7,start+i,p-12,.77,79)
            if i%4 == 0 and (power <= 2 or b%4 == 0):
                hit(11,start+i,p+12,2.7,70)
        if style == 'waltz' or b%4 == 3 or voice == 1:
            for i in range(12):
                hit(15,start+i*4/3,arp[pattern[i%8]]-12,1.2,84)
        # Drum kit, pickups and tom runs
        def drum(x,n,v):
            hit(9,start+x,n,.42,v)
        fill = b%8 == 7
        if b%8 == 0 or (power == 4 and b%4 == 0):
            drum(0,49 if b%16 == 0 else 57,110)
        kicks = {'rush':[0,2,6,8,10,14], 'rock':[0,3,6,8,11,14],
                 'half':[0,6,11], 'break':[0,3,7,10,14],
                 'metal':riff,'waltz':[0,6,8,14]}[style]
        for x in kicks:
            if fill and x >= 12: continue
            drum(x,36,112 if x%4 == 0 else 99)
        for x in ([8] if style == 'half' else [4,12]):
            if not fill or x < 12: drum(x,38,116)
        if style == 'break':
            for x in [2,6,9,11]: drum(x,40,65 if x != 9 else 87)
        for x in range(0,12 if fill else 16,1 if style == 'break' else 2):
            cym = 51 if power == 4 and b%8 >= 4 else 46 if x%8 == 6 else 42
            drum(x,cym,88 if x%4 == 0 else 61 if x%2 else 75)
        if fill:
            run = [38,38,50,48,47,45,43,41] if b%16 == 15 else [38,50,47,43]
            for i,n in enumerate(run): drum(12+i*4/len(run),n,92+i*3)
        if b%8 in (0,7):
            for x in ([0] if not fill else [8,11,14]):
                hit(14,start+x,root+12,1.95,101)

end = len(scenes)*512*120
score = bytearray(b'MThd'+pack('>IHHH',6,1,len(tracks),480))
for track in tracks:
    prev = 0
    active = set()
    buf = bytearray()
    for tick,priority,data in sorted(track,key=lambda e:e[:2]):
        if priority == 2:
            assert data[1] not in active, (tick,data)
            active.add(data[1])
        elif priority == 0:
            active.remove(data[1])
        buf += vlq(tick-prev)+data
        prev = tick
    assert not active and prev <= end
    buf += vlq(end-prev)+b'\xff\x2f\x00'
    score += b'MTrk'+pack('>I',len(buf))+buf
path = Path(__file__).resolve().parents[1]/'src/music/D_VIOLET.mid'
path.parent.mkdir(exist_ok=True,parents=True)
path.write_bytes(score)
print(path,len(score),sum(128*60/m[2] for m in scenes))
