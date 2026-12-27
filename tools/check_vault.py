"""Audit the generated UDMF, independently of the layout builder."""
from collections import Counter, defaultdict, deque
from pathlib import Path
import re
from vault import ROOMS, R, S, H, P, V, GROUND, HIGH


def check_vault(wad):
    records=defaultdict(list)
    for row in wad[12:-48].decode('ascii').splitlines()[1:]:
        kind,_,attrs=row.partition(' { ')
        fields={}
        for key,value in re.findall(r'(\w+) = ([^;]+);',attrs):
            fields[key]=int(value) if value.lstrip('-').isdigit() else value.strip('"')
        records[kind].append(fields)
    vertices=[(p['x'],p['y']) for p in records['vertex']]
    sides=records['sidedef']
    sectors=records['sector']
    assert len(set(vertices))==len(vertices)
    balance=Counter()
    edges=set()
    spans=defaultdict(list)
    shutters=defaultdict(list)
    lab_headers=Counter()
    for line in records['linedef']:
        a,b=vertices[line['v1']],vertices[line['v2']]
        edge=tuple(sorted((a,b)))
        assert a!=b and edge not in edges,edge
        edges.add(edge)
        front=sides[line['sidefront']]
        for key in ('sidefront','sideback'):
            if key not in line: continue
            tex=sides[line[key]]['texturetop']
            if tex.startswith('VVLB'):
                lab_headers[tex]+=1
                assert abs(a[0]-b[0])+abs(a[1]-b[1])==128
                assert 'sideback' in line
                sky=sectors[sides[line[key]]['sector']]['heightceiling']
                opposite='sideback' if key=='sidefront' else 'sidefront'
                low=sectors[sides[line[opposite]]['sector']]['heightceiling']
                assert (sky,low)==(192,128)
        if front['texturetop'].startswith('VVGT'):
            shutters[front['texturetop'],a[1]].append((a[0],front['offsetx']))
        for key,sign in [('sidefront',1),('sideback',-1)]:
            if key not in line: continue
            sector=sides[line[key]]['sector']
            balance[sector,a]+=sign
            balance[sector,b]-=sign
        # Horizontal ray to the east finds the sector beneath each cell.
        if a[1]!=b[1]:
            assert abs(a[1]-b[1])<=128
            west='sideback' if b[1]>a[1] else 'sidefront'
            sector=sides[line[west]]['sector'] if west in line else None
            spans[min(a[1],b[1])//128].append((a,b,sector))
    assert not any(balance.values()),[p for p,v in balance.items() if v][:6]
    assert lab_headers=={f"VVLB{i:02}":1 for i in range(1,8)}
    assert len(shutters)==20
    for (_,y),panels in shutters.items():
        assert sorted(panels) in ([(-128,0),(0,128)],[(0,128),(128,0)]),panels

    def locate(x,y):
        best=float('inf')
        found=None
        for a,b,sec in spans[int(y//128)]:
            if not min(a[1],b[1])<=y<max(a[1],b[1]): continue
            cross=a[0]+(b[0]-a[0])*(y-a[1])/(b[1]-a[1])
            if x<cross<best: best,found=cross,sec
        return None if found is None else sectors[found]

    # Walk both levels of every tile after the normal doors have opened.
    # A passable step is at most 24 units, with 56 units of headroom.
    floors=defaultdict(set)
    slopes={}
    for j in spans:
        for i in range(-18,18):
            sec=locate(i*128+64,j*128+64)
            if sec is None: continue
            tag=sec['id']
            if 201<=tag<=210: continue
            lo,hi=sec['heightfloor'],sec['heightceiling']
            if 301<=tag<=310: hi=124
            if 101<=tag<=110:
                assert lo<=48 and hi>=184
                floors[i,j].add(128)
            if 'floorplane_b' in sec:
                slopes[i,j]=-float(sec['floorplane_b'])/float(sec['floorplane_c'])
                lo=round(slopes[i,j]*(j*128+64)-float(sec['floorplane_d'])/float(sec['floorplane_c']))
            if hi-lo>=56: floors[i,j].add(lo)
    seen=set()
    todo=[(0,-121,0)]
    while todo:
        node=todo.pop()
        if node in seen: continue
        seen.add(node)
        i,j,z=node
        for key in [(i+1,j),(i-1,j),(i,j+1),(i,j-1)]:
            for dest in floors.get(key,()):
                # Compare the height on either side of the shared edge.
                half_step=(key[1]-j)*64
                src_edge=z+slopes.get((i,j),0)*half_step
                dst_edge=dest-slopes.get(key,0)*half_step
                if abs(dst_edge-src_edge)<=24.001: todo.append((*key,dest))
    # The optional laboratory must be reachable before any shutter opens.
    lab=[p for p in records['thing'] if 30201<=p['type']<=30207]
    assert len(lab)==27
    assert [p["height"] for p in lab if p["type"]==30207]==[24]
    from math import cos,sin,tau
    # Hub tests are independent of laboratory()'s route definitions.
    hub={(x,y) for x in range(-3,3) for y in range(-131,-123)}
    assert all((*cell,0) in seen for cell in hub)
    lab_floor={node[:2] for node in seen if node[1]<-121}
    def adjacent(cell):
        x,y=cell
        return {(x-1,y),(x+1,y),(x,y-1),(x,y+1)}
    def distances(start,allowed):
        queue=deque([(start,0)])
        dist={}
        while queue:
            node,d=queue.popleft()
            if node in dist: continue
            dist[node]=d
            queue.extend((n,d+1) for n in adjacent(node)&allowed if n not in dist)
        return dist
    # Six self-contained labs plus the separate armory passage. Each has
    # exactly one boundary edge to the hub and no shortcut to another bay.
    components=[]
    remaining=lab_floor-hub
    while remaining:
        component=set(distances(next(iter(remaining)),remaining))
        components.append(component)
        remaining-=component
    assert len(components)==7
    assert all(sum(len(adjacent(c)&hub) for c in part)==1 for part in components)
    walk=distances((0,-127),lab_floor)
    for cx,cy,w,figures,paths in [
            (-9,-124,3,[1],[0]),(9,-124,3,[2,3],[1]),
            (0,-138,4,[1,2,3,4,5,7],[2,3]),
            (-9,-131,3,[5],[4]),(9,-131,3,[4],[4])]:
        bay=[p for p in lab if cx-w<=p['x']/128<cx+w and cy-3<=p['y']/128<cy+3]
        assert sorted(p['type']-30200 for p in bay if p['type']!=30206)==figures
        lamps=[p for p in bay if p['type']==30206]
        assert sorted(p['arg4'] for p in lamps)==paths
        component=next(part for part in components if (cx,cy) in part)
        assert all((cx+x,cy+y) in component for x in range(-w,w) for y in range(-3,3))
        for p in bay:
            cell=p['x']//128,p['y']//128
            assert (*cell,0) in seen and cell in component
            assert walk[cell]<=(15 if cx==0 else 14),('too far from hub',p,walk[cell])
        for p in lamps:
            for tic in range(350):
                t=tau*tic/350
                dx,dy,dz=[(156*cos(t),156*sin(t),0),(232*sin(2*t),0,0),
                          (290*cos(t),145*sin(t),28*sin(2*t)),
                          (-290*cos(t),-145*sin(t),-28*sin(2*t)),
                          ((95+70*cos(2*t))*cos(t),(95+70*cos(2*t))*sin(t),-65*cos(2*t))][p['arg4']]
                x,y=p['x']+dx+.01,p['y']+dy+.01
                assert cx-w<=x/128<cx+w and cy-3<=y/128<cy+3
                sec=locate(x,y)
                assert sec and sec['heightfloor']<p['height']+dz<sec['heightceiling']
    room=next(part for part in components if (-12,-144) in part)
    fixtures=[p for p in lab if (p['x']//128,p['y']//128) in room]
    assert Counter(p['type'] for p in fixtures)=={30204:3,30205:2,30206:5}
    for x,grade in ((-13,.125),(-9,.25)):
        for y in (-139,-138):
            sec=locate(x*128+1,y*128+1)
            unit=float(sec['floorplane_c'])
            assert abs(float(sec['floorplane_b'])/unit+grade)<1e-6
            assert abs(float(sec['floorplane_d'])/unit+139*128*grade)<1e-6
            assert abs(unit**2*(1+grade**2)-1)<1e-6
        assert locate(x*128+1,-137*128+1)['heightfloor']==grade*256
        assert (x,-137,grade*256) in seen
    assert locate(-8.5*128,-141.5*128)['heightfloor']==24
    for p in fixtures:
        if p['type']!=30206: continue
        for tic in range(350):
            t=tau*tic/350
            dx,dy,dz={0:(156*cos(t),156*sin(t),0),5:(108*sin(t),54*cos(t),40*sin(2*t)),
                      6:(85*cos(t),85*sin(t),28*sin(2*t))}[p['arg4']]
            x,y=p['x']+dx,p['y']+dy
            sec=locate(x+.01,y+.01)
            assert sec and (x//128,y//128) in room,(x,y,sec)
            floor=sec['heightfloor']
            if 'floorplane_b' in sec: floor=-(float(sec['floorplane_b'])*y+float(sec['floorplane_d']))/float(sec['floorplane_c'])
            assert floor<p['height']+dz<sec['heightceiling']
    start=-116
    monsters={R,S,H,P,V,GROUND,HIGH,71,3006}
    counts=Counter()
    for num,(name,_,height,*_) in enumerate(ROOMS,1):
        things=[p for p in records['thing'] if start<=p['y']/128<start+height]
        types=Counter(p['type'] for p in things)
        assert types[R]>=2 and bool(types[9800])==(num!=10)
        assert types[71] == types[3006] == int(num >= 6)
        if num>=9: assert all(types[k] for k in (R,S,H,P,V))
        counts.update(types)
        assert (0,start+height-1,0) in seen,name
        for (i,j),levels in floors.items():
            if start<=j<start+height and 128 in levels and len(levels)>1:
                assert (i,j,128) in seen,(name,'inaccessible deck',i,j)
        for p in things:
            x,y=p['x'],p['y']
            sec=locate(x+.01,y+.01)
            assert sec,(name,p)
            z=sec['heightfloor']+p['height']
            assert z<sec['heightceiling'],(name,x,y,z)
            if p['type']==9800: continue
            if p['type'] not in monsters:
                assert (x//128,y//128,z) in seen,(name,'inaccessible pickup',x,y)
                continue
            for dx in (-31,0,31):
                for dy in (-31,0,31):
                    near=locate(x+dx+.01,y+dy+.01)
                    assert near and near['heightfloor']<=z+24 and near['heightceiling']>=z+64,(name,p,dx,dy)
            for other in things:
                if other is p or other['type'] not in monsters: continue
                if max(abs(x-other['x']),abs(y-other['y']))<61:
                    # An intentional stack is safe only on separate levels.
                    floor=locate(other['x']+.01,other['y']+.01)['heightfloor']
                    assert abs(z-other['height']-floor)>=64,(name,p,other)
            cell=(x//128,y//128,z)
            if y//128!=start: assert cell in seen,(name,cell)
            if 101<=sec['id']<=110: assert z==128 or z+64<=104
        start+=height+5
    assert (0,start-5,0) in seen
    assert (counts[P],counts[H],counts[R])==(5,23,68)
    return len(seen),sum(counts[k] for k in monsters)


if __name__=='__main__':
    root=Path(__file__).resolve().parents[1]
    nodes,actors=check_vault((root/'src/maps/TESTMAP.wad').read_bytes())
    print(f'{nodes} reachable floor and bridge positions, {actors} monster slots')
