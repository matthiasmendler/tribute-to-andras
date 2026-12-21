class VJLightLance : Actor
{
    Default
    {
        +NOINTERACTION
        +NOGRAVITY
        +NOBLOCKMAP
        RenderStyle "Add";
        Radius 1;
        Height 1;
    }
    States
    {
    Spawn:
        VJLT A -1 Bright;
        Stop;
    }
    override void Tick()
    {
        Super.Tick();
        if (!master || master.health <= 0) Destroy();
    }
}

class VJFocus : VJLightLance
{
    Default { Scale 0.31; }
    States
    {
    Spawn:
        VJFX A -1 Bright;
        Stop;
    }
}
class VJSpill : VJFocus
{
    Default { Scale 0.052; Alpha 0.38; }
    States
    {
    Spawn:
        VJFX B -1 Bright;
        Stop;
    }
}
class VJStrike : VJFocus
{
    Default { Scale 0.37; }
    States
    {
    Spawn:
        VJFX C -1 Bright;
        Stop;
    }
}


class VJCrown : Actor
{
 Default
 {
  Radius 2;
  Height 3;
  +NOBLOCKMAP
  +DROPOFF
  +THRUACTORS
  +NOTELEPORT
  +NOBLOOD
 }
 States
 {
 Spawn:
  VJGH ABCDEFGHABCDEFGHABCDEFGHABCDEFGH 3 { if (pos.z <= floorz + 0.1) SetStateLabel("Land"); }
  Goto Land;
 Land:
  VJGH I 1 { vel = (0,0,0); }
  VJGH I 315;
 Fade:
  VJGH I 2 A_FadeOut(0.1);
  Loop;
 }
}

class VJBracer : Actor
{
 Default
 {
  Radius 2;
  Height 3;
  +NOBLOCKMAP
  +DROPOFF
  +THRUACTORS
  +NOTELEPORT
  +NOBLOOD
 }
 States
 {
 Spawn:
  VJGA ABCDEFGHABCDEFGHABCDEFGHABCDEFGH 3 { if (pos.z <= floorz + 0.1) SetStateLabel("Land"); }
  Goto Land;
 Land:
  VJGA I 1 { vel = (0,0,0); }
  VJGA I 315;
 Fade:
  VJGA I 2 A_FadeOut(0.1);
  Loop;
 }
}

class VJClaw : Actor
{
 Default
 {
  Radius 2;
  Height 3;
  +NOBLOCKMAP
  +DROPOFF
  +THRUACTORS
  +NOTELEPORT
  +NOBLOOD
 }
 States
 {
 Spawn:
  VJGC ABCDEFGHABCDEFGHABCDEFGHABCDEFGH 3 { if (pos.z <= floorz + 0.1) SetStateLabel("Land"); }
  Goto Land;
 Land:
  VJGC I 1 { vel = (0,0,0); }
  VJGC I 315;
 Fade:
  VJGC I 2 A_FadeOut(0.1);
  Loop;
 }
}

class VJShin : Actor
{
 Default
 {
  Radius 2;
  Height 3;
  +NOBLOCKMAP
  +DROPOFF
  +THRUACTORS
  +NOTELEPORT
  +NOBLOOD
 }
 States
 {
 Spawn:
  VJGS ABCDEFGHABCDEFGHABCDEFGHABCDEFGH 3 { if (pos.z <= floorz + 0.1) SetStateLabel("Land"); }
  Goto Land;
 Land:
  VJGS I 1 { vel = (0,0,0); }
  VJGS I 315;
 Fade:
  VJGS I 2 A_FadeOut(0.1);
  Loop;
 }
}

class VJHeel : Actor
{
 Default
 {
  Radius 2;
  Height 3;
  +NOBLOCKMAP
  +DROPOFF
  +THRUACTORS
  +NOTELEPORT
  +NOBLOOD
 }
 States
 {
 Spawn:
  VJGF ABCDEFGHABCDEFGHABCDEFGHABCDEFGH 3 { if (pos.z <= floorz + 0.1) SetStateLabel("Land"); }
  Goto Land;
 Land:
  VJGF I 1 { vel = (0,0,0); }
  VJGF I 315;
 Fade:
  VJGF I 2 A_FadeOut(0.1);
  Loop;
 }
}

class VJChest : Actor
{
 Default
 {
  Radius 2;
  Height 3;
  +NOBLOCKMAP
  +DROPOFF
  +THRUACTORS
  +NOTELEPORT
  +NOBLOOD
 }
 States
 {
 Spawn:
  VJGT ABCDEFGHABCDEFGHABCDEFGHABCDEFGH 3 { if (pos.z <= floorz + 0.1) SetStateLabel("Land"); }
  Goto Land;
 Land:
  VJGT I 1 { vel = (0,0,0); }
  VJGT I 315;
 Fade:
  VJGT I 2 A_FadeOut(0.1);
  Loop;
 }
}

class VJCorona : VJLightLance
{
 States
 {
 Spawn:
  VJEL ABCDEFGH 2 Bright;
  Loop;
 }
}
class VJFork : VJLightLance
{
 States
 {
 Spawn:
  VJFK A 1 Bright;
  VJFK C 1 Bright;
  VJFK E 1 Bright;
  VJFK H 1 Bright;
  Stop;
 }
}
class VJArcHit : VJFocus
{
 Default { Scale 0.128; }
 States
 {
 Spawn:
  VJFX D 2 Bright;
  VJFX D 2 Bright A_FadeOut(0.52);
  Stop;
 }
}

// Collect before applying damage so death actions cannot disturb the trace.
class VJStormTrace : LineTracer
{
    Array<Actor> victims;

    bool AlreadyHit(Actor candidate)
    {
        for (int i = 0; i < victims.Size(); i++)
        {
            if (victims[i] == candidate) return true;
        }
        return false;
    }

    override ETraceStatus TraceCallback()
    {
        if (Results.HitType == TRACE_CrossingPortal) return TRACE_Skip;
        if (Results.HitType != TRACE_HitActor) return TRACE_Stop;
        Actor candidate = Results.HitActor;
        if (candidate && candidate.bShootable && !AlreadyHit(candidate))
            victims.Push(candidate);
        return TRACE_Skip;
    }
}

// A travelling surface discharge. Each front rechecks solid geometry before it advances.
class VJSurfaceWave : Actor
{
    Default
    {
        +NOINTERACTION
        +NOGRAVITY
        +NOBLOCKMAP
        Radius 1;
        Height 1;
    }
    States
    {
    Spawn:
        TNT1 A -1;
        Stop;
    }
    Vector3 tips[6];
    double slopes[6];
    double normalYaw;
    int waveAge, arms;
    bool aliveArm[6];

    void BeginSpread(Actor ownerVJ, double normalDeg, int branches)
    {
        master = ownerVJ;
        normalYaw = normalDeg;
        arms = branches;
        for (int i=0;i<arms;i++)
        {
            tips[i]=pos;
            aliveArm[i]=true;
            slopes[i]=frandom[VJSpread](-11,11);
            if (i>=2) slopes[i]+=(i<4 ? 42.0 : -42.0);
        }
        A_StartSound("vesper/crawl",CHAN_BODY,0,0.64,1.0,frandom[VJSpread](0.87,1.15));
    }

    override void Tick()
    {
        Super.Tick();
        if (!master || master.health<=0 || waveAge>=15) { Destroy(); return; }
        waveAge++;
        if (waveAge%2==0) return;
        Vector3 inward=(cos(normalYaw),sin(normalYaw),0);
        double tangentYaw=normalYaw+90;
        for (int i=0;i<arms;i++)
        {
            if (!aliveArm[i]) continue;
            double az=tangentYaw+180*(i%2);
            double tilt=slopes[i]+frandom[VJSpread](-22,22);
            double hop=frandom[VJSpread](16,25);
            Vector3 fromPt=tips[i];
            Vector3 toPt=fromPt+(cos(az)*cos(tilt),sin(az)*cos(tilt),sin(tilt))*hop;
            FLineTraceData probe;
            if (LineTrace(az,hop,-tilt,TRF_ABSPOSITION|TRF_THRUACTORS,fromPt.z,fromPt.x,fromPt.y)
                || !LineTrace(normalYaw,6,0,TRF_ABSPOSITION|TRF_THRUACTORS,toPt.z,toPt.x,toPt.y,probe)
                || !probe.HitLine)
            {
                aliveArm[i]=false;
                continue;
            }
            tips[i]=toPt;
            let strand=Actor.Spawn("VJFork",fromPt);
            if (strand)
            {
                strand.master=master;
                strand.angle=az;
                strand.pitch=90-tilt;
                strand.scale=(0.56-0.014*waveAge,hop/64.0);
                strand.alpha=1.0-0.032*waveAge;
            }
            if (i<2 && waveAge%4==1)
            {
                let glow=Actor.Spawn("VJArcHit",toPt);
                if (glow) { glow.master=master; glow.scale=(0.067,0.067); }
            }
            Vector3 rel=toPt-pos;
            for (int h=0;h<3;h++)
            {
                double kick=frandom[VJSpread](0.1,1.7);
                double jitter=frandom[VJSpread](-1.5,1.5);
                A_SpawnParticle("81 ff c1",SPF_FULLBRIGHT,random[VJSpread](5,14),
                    frandom[VJSpread](0.45,1.5),0,rel.x,rel.y,rel.z,
                    -inward.x*kick+cos(az)*jitter,-inward.y*kick+sin(az)*jitter,
                    frandom[VJSpread](-1,2),0,0,-0.17);
            }
        }
    }
}

class VJTealLance : VJLightLance
{
    States
    {
    Spawn:
        VQTL ABCDEFGHIJKLMNOP 1 Bright;
        Loop;
    }
}
class VJTealCorona : VJLightLance
{
    States
    {
    Spawn:
        VQTC ABCDEFGH 2 Bright;
        Loop;
    }
}
class VJTealSpill : VJSpill
{
    States
    {
    Spawn:
        VQTF A -1 Bright;
        Stop;
    }
}
class VJTealStrike : VJStrike
{
    States
    {
    Spawn:
        VQTF B -1 Bright;
        Stop;
    }
}

class TAASorcerer : ShotgunGuy replaces ShotgunGuy
{
    Default
    {
        Tag "Sorcerer";
        Health 65;
        GibHealth 38;
        Speed 5;
        PainChance 95;
        MeleeRange 64;
        Obituary "%o stood in Sorcerer's lance.";
        HitObituary "%o caught Sorcerer's heel.";
    }

    Actor coronaFx, shaftFx, handFx, wallFx;
    Actor poolFx[4];
    double fixedYaw, fixedPitch;
    int castAge, arcReady;
    bool emitting, charging;

    Actor LampAt(class<Actor> kind, Vector3 spot)
    {
        let lamp = Actor.Spawn(kind,spot);
        if (lamp) lamp.master = self;
        return lamp;
    }

    Actor splitFx[4];
    Actor aquaShaft, aquaHalo, spinHub;
    double rotorAt, rotorAngle;
    int rotorAge;
    bool poolTeal[4];
    bool wallTeal;
    Array<Actor> rotorHits;

    void EndSplit()
    {
        for (int i=0;i<4;i++)
        {
            if (splitFx[i]) splitFx[i].Destroy();
            splitFx[i]=null;
        }
        if (aquaShaft) aquaShaft.Destroy();
        if (aquaHalo) aquaHalo.Destroy();
        if (spinHub) spinHub.Destroy();
        aquaShaft=null;
        aquaHalo=null;
        spinHub=null;
        rotorAge=0;
        rotorAt=0;
        rotorAngle=0;
        rotorHits.Clear();
    }

    void Electrify(Line wallLine, Vector3 contactPt, double approach, int arms)
    {
        if (!wallLine) return;
        double normalDeg=atan2(wallLine.delta.y,wallLine.delta.x)+90;
        if (cos(normalDeg-approach)<0) normalDeg+=180;
        Vector3 anchorPt=contactPt-(cos(normalDeg),sin(normalDeg),0)*3.1;
        let wave=VJSurfaceWave(Actor.Spawn("VJSurfaceWave",anchorPt));
        if (wave) wave.BeginSpread(self,normalDeg,arms);
    }

    void ScatterCharge(Vector3 originPt, int qty)
    {
        Vector3 rel=originPt-pos;
        for (int i=0;i<qty;i++)
        {
            double phi=frandom[VJScatter](0,360);
            double kick=frandom[VJScatter](0.4,4.2);
            A_SpawnParticle("c3 ff ed",SPF_FULLBRIGHT,random[VJScatter](5,15),
                frandom[VJScatter](0.55,2.1),0,rel.x,rel.y,rel.z,
                cos(phi)*kick,sin(phi)*kick,frandom[VJScatter](-1.7,3.8),0,0,-0.21);
        }
    }

    // Earliest illuminated point in any live, unoccluded scream.
    double SplitDistance(Vector3 src,Vector3 beamDir,double reach)
    {
        let it=ThinkerIterator.Create("CantorVoice");
        CantorVoice voice;
        double chosen=reach;
        while ((voice=CantorVoice(it.Next()))!=null)
        {
            double headDist=min(896.0,voice.elapsed*20.0);
            double tailDist=max(0.0,(voice.elapsed-voice.releaseAt)*20.0);
            if (headDist<=tailDist) continue;
            Vector3 rel=src-voice.pos;
            Vector3 axis=voice.axisDir;
            for (double d=1;d<chosen;d+=4)
            {
                Vector3 v=rel+beamDir*d;
                double axial=v.x*axis.x+v.y*axis.y+v.z*axis.z;
                if (axial<=tailDist || axial>headDist) continue;
                Vector3 lateral=v-axis*axial;
                double r=voice.BowlRadius(axial);
                if (lateral.x*lateral.x+lateral.y*lateral.y+lateral.z*lateral.z>r*r) continue;
                double planar=sqrt(v.x*v.x+v.y*v.y);
                if (LineTrace(atan2(v.y,v.x),max(0.01,sqrt(planar*planar+v.z*v.z)-0.25),
                    -atan2(v.z,max(0.01,planar)),TRF_ABSPOSITION|TRF_THRUACTORS,
                    voice.pos.z,voice.pos.x,voice.pos.y))
                {
                    d+=12;
                    continue;
                }
                chosen=d;
                break;
            }
        }
        return chosen;
    }

    void SpinLance(Vector3 src,Vector3 beamDir,double reach,double crossing)
    {
        double remainingLen=reach-crossing;
        Vector3 nexus=src+beamDir*crossing;
        if (!aquaShaft) aquaShaft=LampAt("VJTealLance",nexus);
        if (!aquaHalo) aquaHalo=LampAt("VJTealCorona",nexus);
        if (aquaShaft)
        {
            aquaShaft.SetOrigin(nexus,true);
            aquaShaft.angle=fixedYaw;
            aquaShaft.pitch=90+fixedPitch;
            aquaShaft.scale=(2.5*(1.0+0.045*sin(castAge*89)),remainingLen/64.0);
        }
        if (aquaHalo)
        {
            aquaHalo.SetOrigin(nexus,true);
            aquaHalo.angle=fixedYaw;
            aquaHalo.pitch=90+fixedPitch;
            aquaHalo.scale=(min(1.0,remainingLen/75.0),remainingLen/64.0);
        }
        bool launchNow=rotorAge==0 || rotorAt>=reach;
        if (launchNow)
        {
            rotorAge=0;
            rotorAt=crossing;
            let crack=LampAt("VJArcHit",nexus);
            if (crack)
            {
                crack.scale=(0.24,0.24);
                crack.A_StartSound("vesper/prism",CHAN_BODY,0,0.78,1.0,frandom[VJPrism](0.9,1.1));
            }
            ScatterCharge(nexus,12);
        }
        rotorAt=max(rotorAt,crossing);
        Vector3 hub=src+beamDir*rotorAt;
        if (!spinHub) spinHub=LampAt("VJTealStrike",hub);
        if (spinHub)
        {
            spinHub.SetOrigin(hub,!launchNow);
            spinHub.scale=(0.26,0.26);
        }
        // Two orthonormal directions in the plane normal to the pitched shaft.
        Vector3 across=(-sin(fixedYaw),cos(fixedYaw),0);
        Vector3 riseDir=(sin(fixedPitch)*cos(fixedYaw),sin(fixedPitch)*sin(fixedYaw),cos(fixedPitch));
        double extent=min(1024.0,24.0+rotorAge*125.0);
        if (castAge%3==0) rotorHits.Clear();
        for (int k=0;k<4;k++)
        {
            double theta=rotorAngle+k*90;
            Vector3 dir=across*cos(theta)+riseDir*sin(theta);
            double az=atan2(dir.y,dir.x);
            double elev=-atan2(dir.z,max(0.000001,sqrt(dir.x*dir.x+dir.y*dir.y)));
            FLineTraceData cut;
            bool struck=LineTrace(az,extent,elev,TRF_ABSPOSITION|TRF_THRUACTORS,hub.z,hub.x,hub.y,cut);
            double span=struck ? clamp(cut.Distance,0.1,extent) : extent;
            if (!splitFx[k]) splitFx[k]=LampAt("VJTealLance",hub);
            if (splitFx[k])
            {
                splitFx[k].SetOrigin(hub,!launchNow);
                splitFx[k].angle=az;
                splitFx[k].pitch=90+elev;
                splitFx[k].scale=(1.25,span/64.0);
            }
            Vector3 impact=hub+dir*max(0.0,span-2);
            if (struck && (k+castAge)%4==0)
            {
                ScatterCharge(impact,7);
                if (cut.HitLine && (k+castAge)%8==0) Electrify(cut.HitLine,cut.HitLocation,az,2);
            }
            // Short trails mark the helix, with the positions clipped to the actual rays.
            for (int h=0;h<3;h++)
            {
                Vector3 rel=hub-pos+dir*min(span,(h+1)*32.0);
                A_SpawnParticle("19 ff ec",SPF_FULLBRIGHT,6,2.4-h*0.35,0,rel.x,rel.y,rel.z,
                    dir.x*0.6,dir.y*0.6,dir.z*0.6);
            }
            VJStormTrace scan=new("VJStormTrace");
            scan.Trace(hub,level.PointInSector(hub.xy),dir,span,
                TRACE_ReportPortals,Line.ML_BLOCKEVERYTHING | Line.ML_BLOCKHITSCAN,false,self);
            for (int j=0;j<scan.victims.Size();j++)
            {
                Actor who=scan.victims[j];
                if (!who || who==self || !who.bShootable) continue;
                bool wasHit=false;
                for (int n=0;n<rotorHits.Size();n++)
                    if (rotorHits[n]==who) { wasHit=true; break; }
                if (wasHit) continue;
                rotorHits.Push(who);
                who.DamageMobj(self,self,3,'VesperBeam',0,az);
            }
        }
        rotorAngle+=17.0;
        rotorAge++;
        rotorAt+=min(44.0,max(1.0,remainingLen/10.0));
    }


    void ClearLance()
    {
        EndSplit();
        if (charging || emitting) A_StopSound(CHAN_WEAPON);
        charging = false;
        emitting = false;
        if (coronaFx) coronaFx.Destroy();
        coronaFx = null;
        if (shaftFx) shaftFx.Destroy();
        if (handFx) handFx.Destroy();
        if (wallFx) wallFx.Destroy();
        shaftFx = null;
        handFx = null;
        wallFx = null;
        for (int j=0; j<4; j++)
        {
            if (poolFx[j]) poolFx[j].Destroy();
            poolFx[j] = null;
        }
    }

    Vector3 FingerOffset()
    {
        return (42.4*cos(angle)+3.3*sin(angle),42.4*sin(angle)-3.3*cos(angle),38.2);
    }

    void LockLance()
    {
        ClearLance();
        if (!target || target.health <= 0) return;
        A_FaceTarget();
        Vector3 off = FingerOffset();
        Vector3 delta = Vec3To(target) - off;
        delta.z += target.height * 0.5;
        double flatDist = sqrt(delta.x*delta.x + delta.y*delta.y);
        if (delta.x*cos(angle)+delta.y*sin(angle) <= 0) return;
        fixedYaw = atan2(delta.y,delta.x);
        fixedPitch = -atan2(delta.z,max(0.01,flatDist));
        castAge = 0;
        arcReady = 0;
        emitting = true;
        A_StartSound("vesper/lance",CHAN_WEAPON,CHANF_LOOP,0.82);
    }


    // Pick a point on the live beam. Probe horizontally for solid map surfaces.
    void ThrowFork(Vector3 startPt, VJStormTrace pulseScan)
    {
        double sideTurn = random[VJArc](0,1) == 1 ? 90.0 : -90.0;
        double skew = frandom[VJArc](-22.0,22.0);
        for (int probe=0; probe<4; probe++)
        {
            double az = fixedYaw + skew + sideTurn;
            if (probe == 1) az -= 2*sideTurn;
            if (probe == 2) az = fixedYaw + skew*0.5;
            if (probe == 3) az = fixedYaw + 180 + skew*0.5;
            FLineTraceData surfaceRay;
            if (!LineTrace(az,512,0,TRF_ABSPOSITION|TRF_THRUACTORS,
                           startPt.z,startPt.x,startPt.y,surfaceRay)) continue;
            if (!surfaceRay.HitLine || surfaceRay.Distance < 12 || surfaceRay.Distance > 512) continue;
            double span = surfaceRay.Distance;
            let boltFx = LampAt("VJFork",startPt);
            if (boltFx)
            {
                boltFx.angle = az;
                boltFx.pitch = 90;
                boltFx.scale = (1.0,span/64.0);
            }
            Vector3 endPt = startPt + (cos(az)*(span-1.5),sin(az)*(span-1.5),0);
            Electrify(surfaceRay.HitLine,surfaceRay.HitLocation,az,6);
            ScatterCharge(endPt,20);
            let sparkFx = LampAt("VJArcHit",endPt);
            if (sparkFx)
                sparkFx.A_StartSound("vesper/snap",CHAN_BODY,0,0.54,1.0,frandom[VJArc](0.88,1.18));
            // No splash. One mild contact hit on the trunk, never doubled on any beam victim.
            if (castAge >= arcReady)
            {
                FLineTraceData contactRay;
                if (LineTrace(az,span,0,TRF_ABSPOSITION,startPt.z,startPt.x,startPt.y,contactRay)
                    && contactRay.HitActor && contactRay.HitActor != self && !pulseScan.AlreadyHit(contactRay.HitActor))
                {
                    arcReady = castAge + 10;
                    contactRay.HitActor.DamageMobj(self,self,2,'VesperArc',0,az);
                }
            }
            return;
        }
    }

    void SustainLance()
    {
        Vector3 off = FingerOffset();
        Vector3 src = Vec3Offset(off.x,off.y,off.z);
        // Keep the hands from reaching through a wall or a closing door.
        FLineTraceData guard;
        if (LineTrace(atan2(off.y,off.x),sqrt(off.x*off.x+off.y*off.y),0,
                      TRF_THRUACTORS,off.z,0,0,guard))
        {
            ClearLance();
            return;
        }
        Vector3 beamDir = (cos(fixedPitch)*cos(fixedYaw),cos(fixedPitch)*sin(fixedYaw),-sin(fixedPitch));
        FLineTraceData ray;
        bool struck = LineTrace(fixedYaw,2048,fixedPitch,TRF_ABSPOSITION|TRF_THRUACTORS,src.z,src.x,src.y,ray);
        double reach = struck ? clamp(ray.Distance,0.1,2048.0) : 2048.0;
        double crossing=SplitDistance(src,beamDir,reach);
        bool inWave=crossing<reach;
        if (!inWave && aquaShaft) EndSplit();
        if (!shaftFx) shaftFx = LampAt("VJLightLance",src);
        if (shaftFx)
        {
            shaftFx.SetOrigin(src,true);
            shaftFx.angle = fixedYaw;
            // Local +Z is the long axis. Only the length changes on impact.
            shaftFx.pitch = 90 + fixedPitch;
            shaftFx.scale = (2.5*(1.0+0.045*sin(castAge*89)),crossing/64.0);
        }
        if (!coronaFx) coronaFx = LampAt("VJCorona",src);
        if (coronaFx)
        {
            coronaFx.SetOrigin(src,true);
            coronaFx.angle = fixedYaw;
            coronaFx.pitch = 90 + fixedPitch;
            coronaFx.scale = (min(1.0,crossing/75.0),crossing/64.0);
        }
        if (!handFx) handFx = LampAt("VJFocus",src);
        if (handFx) handFx.SetOrigin(src,true);
        Vector3 tip = src + beamDir*max(0.0,reach-2.0);
        if (struck)
        {
            if (castAge%12==0 && ray.HitLine) Electrify(ray.HitLine,ray.HitLocation,fixedYaw,6);
            if (castAge%3==0) ScatterCharge(tip,8);
            if (wallFx && wallTeal!=inWave) { wallFx.Destroy(); wallFx=null; }
            wallTeal=inWave;
            if (!wallFx)
            {
                if (inWave) wallFx=LampAt("VJTealStrike",tip);
                else wallFx=LampAt("VJStrike",tip);
            }
            if (wallFx) wallFx.SetOrigin(tip,false);
        }
        else if (wallFx)
        {
            wallFx.Destroy();
            wallFx = null;
        }
        int count = clamp(int(reach/104.0),0,4);
        for (int j=0; j<4; j++)
        {
            if (j<count)
            {
                Vector3 pt = src + beamDir*(reach*(j+1)/(count+1.0));
                bool tealNow=reach*(j+1)/(count+1.0)>=crossing;
                if (poolFx[j] && poolTeal[j]!=tealNow) { poolFx[j].Destroy(); poolFx[j]=null; }
                poolTeal[j]=tealNow;
                if (!poolFx[j])
                {
                    if (tealNow) poolFx[j]=LampAt("VJTealSpill",pt);
                    else poolFx[j]=LampAt("VJSpill",pt);
                }
                if (poolFx[j]) poolFx[j].SetOrigin(pt,false);
            }
            else if (poolFx[j])
            {
                poolFx[j].Destroy();
                poolFx[j] = null;
            }
        }
        if (inWave) SpinLance(src,beamDir,reach,crossing);
        // A geometry-only ray sets the end of the shaft every tic.
        // On each damage pulse, walk that exact segment, ignoring the caster.
        if (castAge%3 == 0)
        {
            VJStormTrace pulseScan = new("VJStormTrace");
            pulseScan.Trace(src, level.PointInSector(src.xy), beamDir, reach,
                TRACE_ReportPortals, Line.ML_BLOCKEVERYTHING | Line.ML_BLOCKHITSCAN, false, self);
            ScatterCharge(src,4);
            if (castAge%6 == 0 && reach > 20)
            {
                double alongRay = frandom[VJArc](0.06,0.96);
                if (castAge%18 == 0) alongRay = max(0.06,1.0-64.0/reach);
                ThrowFork(src + beamDir*(reach*alongRay),pulseScan);
                if (castAge%12==0 && reach>100)
                    ThrowFork(src + beamDir*(reach*frandom[VJArc](0.08,0.65)),pulseScan);
            }
            for (int i = 0; i < pulseScan.victims.Size(); i++)
            {
                Actor recipient = pulseScan.victims[i];
                if (recipient && recipient != self && recipient.bShootable)
                    recipient.DamageMobj(self,self,6,'VesperBeam',0,fixedYaw);
            }
        }
        castAge++;
    }

    override void Tick()
    {
        Super.Tick();
        if (!emitting && !charging) return;
        if (health <= 0 || CurState == null) { ClearLance(); return; }
        if (emitting && sprite == GetSpriteIndex('VJBM')) SustainLance();
        else if (!charging || sprite != GetSpriteIndex('VJCH')) ClearLance();
    }

    States
    {
    Spawn:
        VJID ABCDEFGHIJKLMNOPQRSTU 11 A_Look;
        Loop;
    See:
        VJWK A 2 A_Chase;
        VJWK B 2;
        VJWK C 2 A_Chase;
        VJWK D 2;
        VJWK E 2 A_Chase;
        VJWK F 2;
        VJWK G 2 A_Chase;
        VJWK H 2;
        VJWK I 2 A_Chase;
        VJWK J 2;
        VJWK K 2 A_Chase;
        VJWK L 2;
        VJWK M 2 A_Chase;
        VJWK N 2;
        VJWK O 2 A_Chase;
        VJWK P 2;
        VJWK Q 2 A_Chase;
        VJWK R 2;
        Loop;
    Missile:
        VJCH A 6
        {
            A_FaceTarget();
            charging = true;
            A_StartSound("vesper/charge",CHAN_WEAPON,0,0.8);
        }
        VJCH BCDE 6 A_FaceTarget;
        VJCH F 3 A_FaceTarget;
        VJCH GHI 2 A_FaceTarget;
        VJBM A 6 { LockLance(); }
        VJBM BCDEFGHIJKLM 6;
        VJBM N 2;
        VJEN A 4 { ClearLance(); }
        VJEN BCDEFG 5;
        Goto See;
    Melee:
        VJKK ABCD 2 A_FaceTarget;
        VJKK E 2 A_StartSound("vesper/whoosh",CHAN_WEAPON);
        VJKK FGHI 2;
        VJKK J 2 A_CustomMeleeAttack(random(4,8),"vesper/thump");
        VJKK KLMNOPQR 2;
        Goto See;
    Pain:
        VJPN A 2 { ClearLance(); A_Pain(); }
        VJPN BC 2;
        Goto See;
    Death:
        VJDE A 3 { ClearLance(); A_Scream(); }
        VJDE BC 4;
        VJDE D 3;
        VJDE E 4 A_NoBlocking;
        VJDE F 3;
        VJDE G 4;
        VJDE H 3;
        VJDE I 4;
        VJDE J 3;
        VJDE K 4;
        VJDE L 3;
        VJDE M 4;
        VJDE N 3;
        VJDE O 4;
        VJDE P 3;
        VJDE Q 4 A_StartSound("vesper/thump",CHAN_BODY);
        VJDE R 3;
        VJDE S 4;
        VJDE T 3;
        VJDE U 4;
        VJDE V 3;
        VJDE W 4;
        VJDE X -1;
        Stop;
    XDeath:
        VJPN A 1
        {
            ClearLance();
            A_NoBlocking();
            A_XScream();
            A_StartSound("vesper/burst",CHAN_BODY);
            for (int j=0; j<6; j++)
            {
                class<Actor> chunkType = "VJCrown";
                double spawnZ = 48;
                if (j==1) { chunkType="VJBracer"; spawnZ=32; }
                if (j==2) { chunkType="VJClaw"; spawnZ=31; }
                if (j==3) { chunkType="VJShin"; spawnZ=12; }
                if (j==4) { chunkType="VJHeel"; spawnZ=11; }
                if (j==5) { chunkType="VJChest"; spawnZ=34; }
                double azimuth = angle + j*60 + frandom[VJGib](-24,24);
                double forceXY = frandom[VJGib](2.3,5.3);
                let debrisFx = Actor.Spawn(chunkType,Vec3Offset(0,0,spawnZ));
                if (debrisFx)
                {
                    debrisFx.angle = azimuth;
                    debrisFx.vel = (cos(azimuth)*forceXY,sin(azimuth)*forceXY,frandom[VJGib](3,7));
                }
            }
            for (int k=0; k<54; k++)
            {
                double theta = frandom[VJGib](0,360);
                double speedXY = frandom[VJGib](1,6);
                A_SpawnParticle("91 0c 18",0,random[VJGib](9,18),frandom[VJGib](1.3,4.0),
                    0,0,0,frandom[VJGib](12,44),cos(theta)*speedXY,sin(theta)*speedXY,frandom[VJGib](-2,6),0,0,-0.45);
            }
        }
        Stop;
    Raise:
        VJDE XWVUTSRQPONMLKJIHGFEDCBA 3;
        Goto See;
    }
}
