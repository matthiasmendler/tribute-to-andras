
 // One damage budget per wave, shared across every pane and its descendants.
class PrismFront : Actor
{
    Default
    {
        +NOINTERACTION
        +NOGRAVITY
        +NOBLOCKMAP
        Radius 1;
        Height 1;
    }

    int spent[MAXPLAYERS];
    Array<CantorVoice> voices;

    // One search per front per tick, independent of the number of panes.
    override void Tick()
    {
        Super.Tick();
        voices.Clear();
        let it = ThinkerIterator.Create("CantorVoice");
        CantorVoice voice;
        while ((voice = CantorVoice(it.Next())) != null) voices.Push(voice);
    }

    States
    {
    Spawn:
        TNT1 A 100;
        Stop;
    }

    void Strike(int slot, Actor pane, int amount)
    {
        Actor victim = players[slot].mo;
        if (!victim || victim.health <= 0 || !victim.bShootable) return;
        int loss = min(amount, (amount == 16 ? 16 : 32) - spent[slot]);
        if (loss <= 0 || !pane.CheckSight(victim)) return;
        spent[slot] += loss;
        victim.DamageMobj(pane, master, loss, 'PrismGlass', 0, pane.angle);
    }
}

class PrismPane : Actor
{
    Default
    {
        +NOINTERACTION
        +NOGRAVITY
        +NOBLOCKMAP
        Radius 1;
        Height 1;
        RenderStyle "Add";
    }

    States
    {
    Spawn:
        PRGL A -1 Bright;
        Stop;
    Broken:
        PRGL B -1 Bright;
        Stop;
    Skid:
        PRGL C -1 Bright;
        Stop;
    }

    PrismFront front;
    double travel, slope, pace, lift, spinRate;
    int age, kind; // 0 pane, 1 sonic shard, 2 surface debris
    bool floorChip, sliding;

    // Sample the active portion of the Rioter's travelling pressure envelope.
    bool Resonates(Vector3 pt)
    {
        for (int i=0; i<front.voices.Size(); i++)
        {
            CantorVoice voice = front.voices[i];
            if (!voice) continue;
            Vector3 delta = pt - voice.pos;
            Vector3 axis = voice.axisDir;
            double axial = delta.x*axis.x + delta.y*axis.y + delta.z*axis.z;
            if (axial <= max(0.0, (voice.elapsed-voice.releaseAt)*20.0)
                || axial > min(896.0, voice.elapsed*20.0)) continue;
            Vector3 side = delta - axis*axial;
            double rim = voice.BowlRadius(axial);
            if (side.lengthSquared() > rim*rim) continue;
            if (!LineTrace(atan2(delta.y,delta.x), max(0.01,delta.length()-0.1),
                -atan2(delta.z,max(0.01,delta.xy.length())), TRF_ABSPOSITION|TRF_THRUACTORS,
                voice.pos.z,voice.pos.x,voice.pos.y)) return true;
        }
        return false;
    }

    void Fracture(bool sonic, int surface = 0, double scatterYaw = 0)
    {
        bool wallHit = surface == FLineTraceData.TRACE_HitWall;
        bool groundHit = surface == FLineTraceData.TRACE_HitFloor;
        int count = sonic ? 7 : 5;
        for (int i=0; i<count; i++)
        {
            let chip = PrismPane(Spawn("PrismPane", pos));
            if (!chip) continue;
            chip.front = front;
            chip.kind = sonic ? 1 : 2;
            if (sonic)
            {
                chip.SetStateLabel("Broken");
                chip.angle = angle + (i-3)*11.0+FRandom[Prism](-4,4);
                chip.pace = pace*FRandom[Prism](0.72,1.26);
                chip.lift = pace*slope+FRandom[Prism](-8,12);
            }
            else
            {
                // Three ruby floor chips keep the old contact damage. Gold
                // splinters use the sonic mesh but never steer or deal damage.
                chip.floorChip = groundHit && i<3;
                if (chip.floorChip) chip.SetStateLabel("Skid");
                else chip.SetStateLabel("Broken");
                if (wallHit)
                {
                    chip.angle = scatterYaw + (i-2)*33.0 + FRandom[Prism](-9,9);
                    chip.lift = (i-2)*3.6 + FRandom[Prism](-2,2);
                }
                else
                {
                    chip.angle = angle + FRandom[Prism](-58,58);
                    chip.lift = groundHit ? FRandom[Prism](1.1,3.8) : FRandom[Prism](-11,-4);
                }
                chip.pace = FRandom[Prism](7,16);
            }
            chip.spinRate = FRandom[Prism](-38,38);
            double sz = sonic ? clamp(travel/310.0,0.65,2.95)*FRandom[Prism](0.7,1.45)
                              : FRandom[Prism](0.8,1.85);
            chip.scale = (sz,sz);
        }
        if (sonic || random[Prism](0,4)==0) A_StartSound("prism/break",CHAN_BODY,0,sonic ? 0.85 : 0.35);
        for (int k=0;k<(sonic ? 19 : 10);k++)
            A_SpawnParticle("ff df 87",SPF_FULLBRIGHT,random[Prism](5,16),FRandom[Prism](0.6,2.5),
                0,0,0,0,FRandom[Prism](-6,6),FRandom[Prism](-6,6),FRandom[Prism](-3,6),0,0,-0.36);
        Destroy();
    }

    // Only sonic shards steer. Start gently so the initial fan is still visible.
    void SeekVictim()
    {
        Actor victim = front.tracer;
        if (!victim || victim.health <= 0 || !victim.bShootable) return;
        Vector3 delta = Vec3To(victim);
        delta.z += victim.height*0.5;
        double horizontal = delta.xy.length();
        double bearing = atan2(delta.y,delta.x)-angle;
        double turn = atan2(sin(bearing),cos(bearing));
        double turnLimit = min(22.0,4.0*age);
        angle += clamp(turn,-turnLimit,turnLimit);

        // Recover speed from the expanding pane and bend toward chest height.
        pace += clamp(26.0-pace,-0.6,1.8);
        double desiredLift = pace*delta.z/max(pace,horizontal);
        double correction = min(6.0,1.4*age);
        lift += clamp(desiredLift-lift,-correction,correction);
    }

    // Swept path in the plane, including the width between adjacent spokes.
    bool TouchPlayers(Vector3 stepVec)
    {
        double reach = kind == 0 ? travel*0.0655 : scale.x*1.6;
        for (int i=0;i<MAXPLAYERS;i++)
        {
            if (!playeringame[i] || !players[i].mo) continue;
            Actor who = players[i].mo;
            Vector3 delta = Vec3To(who);
            double along = delta.x*cos(angle)+delta.y*sin(angle);
            double crossDist = abs(delta.y*cos(angle)-delta.x*sin(angle));
            if (along < -who.radius || along > stepVec.xy.length()+who.radius || crossDist > who.radius+reach) continue;
            double zHit = stepVec.z*clamp(along/max(0.01,stepVec.xy.length()),0.0,1.0);
            if (zHit < delta.z-2 || zHit > delta.z+who.height+2) continue;
            if (kind==1 && (who.health<=0 || !who.bShootable || !CheckSight(who))) continue;
            front.Strike(i,self,kind==0 ? 16 : (kind==1 ? 8 : 3));
            if (kind==1) return true;
        }
        return false;
    }

    override void Tick()
    {
        Super.Tick();
        age++;
        if (!front || (kind==0 && travel>=1280) || (kind==1 && age>32) || (kind==2 && age>34))
        {
            Destroy();
            return;
        }
        if (kind==0)
        {
            pace = 0.9*min(36.0,8.0+age*0.68);
            lift = pace*slope;
            double sz = max(0.12,(travel+pace)/64.0);
            scale = (sz,sz);
        }
        else
        {
            if (sliding)
            {
                lift = 0;
                pace *= 0.91;
                roll *= 0.72;
                pitch *= 0.72;
            }
            else
            {
                lift -= (kind==2 ? 0.82 : 0.52);
                roll += spinRate;
                pitch += spinRate*0.63;
                if (kind==1) SeekVictim();
                else pace *= 0.98;
            }
            alpha = min(1.0,((kind==1 ? 33 : 35)-age)/(kind==1 ? 6.0 : 11.0));
        }
        Vector3 stepVec = (pace*cos(angle),pace*sin(angle),lift);
        FLineTraceData hit;
        bool blocked = LineTrace(angle,stepVec.length(),-atan2(lift,pace),TRF_THRUACTORS,0,0,0,hit);
        if (blocked) stepVec *= max(0.0,hit.Distance-0.18)/stepVec.length();
        if (kind==0 && front.voices.Size()>0)
        {
            for (int j=0;j<=2;j++)
            {
                Vector3 pt = pos+stepVec*(j*0.5);
                if (!Resonates(pt)) continue;
                SetOrigin(pt,true);
                Fracture(true);
                return;
            }
        }
        if ((kind!=2 || (floorChip && age<=16)) && TouchPlayers(stepVec))
        {
            // A homing shard is spent on contact, so it cannot orbit and hit again.
            Destroy();
            return;
        }
        SetOrigin(pos+stepVec,true);
        travel += pace;
        if (blocked)
        {
            if (kind==0)
            {
                if (hit.HitType == FLineTraceData.TRACE_HitWall)
                {
                    // Select the normal facing back into the incident room.
                    double outward = angle+180;
                    if (hit.HitLine)
                    {
                        outward = atan2(hit.HitLine.delta.y,hit.HitLine.delta.x)+90;
                        if (cos(outward-angle)>0) outward += 180;
                    }
                    Fracture(false,hit.HitType,outward);
                    return;
                }
                if (hit.HitType == FLineTraceData.TRACE_HitFloor ||
                    hit.HitType == FLineTraceData.TRACE_HitCeiling)
                {
                    Fracture(false,hit.HitType);
                    return;
                }
            }
            if (hit.HitType == FLineTraceData.TRACE_HitFloor)
            {
                if (kind==2)
                {
                    // Trace horizontally next tick instead of bouncing in place.
                    sliding = true;
                    lift = 0;
                    pitch = 0;
                    roll = FRandom[Prism](-14,14);
                    pace *= 0.86;
                    return;
                }
                lift = max(0.65,-lift*0.42);
                pace *= 0.77;
                angle += FRandom[Prism](-13,13);
                if (pace>1) return;
            }
            A_SpawnParticle("ff 77 48",SPF_FULLBRIGHT,6,2);
            Destroy();
            return;
        }
        // Lose support at stair edges and bridge lips. A downward trace also
        // sees solid 3D floors where the sector floor is far below the deck.
        if (sliding && !LineTrace(angle,1.5,90,TRF_THRUACTORS,0,0,0))
            sliding = false;
        if (kind==1) A_SpawnParticle("ff bf 47",SPF_FULLBRIGHT,6,2.4);
    }
}

// Fullbright inner bulb viewed through the smoked glass of the locked pose.
class PrismCore : Actor
{
    double radiance;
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
        PRHB A -1 Bright;
        Stop;
    Warm:
        PRHB B -1 Bright;
        Stop;
    Hot:
        PRHB C -1 Bright;
        Stop;
    Flash:
        PRHB D -1 Bright;
        Stop;
    }
}

class PrismDome : Actor
{
    Default
    {
        +NOINTERACTION
        +NOGRAVITY
        +NOBLOCKMAP
        Radius 1;
        Height 1;
        RenderStyle "Translucent";
        Alpha 0.999;
    }
    States
    {
    Spawn:
        PRHD A -1;
        Stop;
    }
}

class TAAPrism : HellKnight replaces HellKnight
{
    const MaxWaveTilt = 35.0;

    Default
    {
        Tag "Prism";
        GibHealth 100;
        Speed 5; // Eleven two-tic steps per ~51-unit walk cycle.
        +NEVERTARGET
        +NOINFIGHTING
        Obituary "%o was cut to pieces by Prism.";
        HitObituary "%o caught Prism's fist.";
    }

    PrismCore bulb;
    PrismDome dome;
    int chargeTime;

    void DimGlass()
    {
        if (bulb) bulb.Destroy();
        bulb = null;
        if (dome) dome.Destroy();
        dome = null;
    }

    override void OnDestroy()
    {
        DimGlass();
        Super.OnDestroy();
    }

    Vector3 BulbCenter()
    {
        return pos+(9.25*cos(angle)-0.55*sin(angle),9.25*sin(angle)+0.55*cos(angle),60.1);
    }

    void LightGlass()
    {
        A_FaceTarget();
        DimGlass();
        chargeTime = 0;
        bulb = PrismCore(Spawn("PrismCore",BulbCenter()));
        if (!bulb) return;
        bulb.angle = angle;
        bulb.scale = (0.38,0.38);
        dome = PrismDome(Spawn("PrismDome",pos));
        if (dome) dome.angle = angle;
    }

    override void Tick()
    {
        Super.Tick();
        if (!bulb) return;
        if (dome)
        {
            dome.SetOrigin(pos,true);
            dome.angle = angle;
        }
        bulb.angle = angle;
        bulb.SetOrigin(BulbCenter(),true);

        // Three peaks on the release tics. The first charge is longer.
        double phase = chargeTime<35 ? chargeTime/35.0 : ((chargeTime-35)%22)/22.0;
        double intensity = chargeTime<35 ? phase*phase : cos(phase*180)**4;

        // Drive the screen halo and physical core from the same three release peaks.
        bulb.radiance = intensity;
        double sizeNow = 0.38+0.62*sqrt(intensity);
        bulb.scale = (sizeNow,sizeNow);
        if (intensity>0.88) bulb.SetStateLabel("Flash");
        else if (intensity>0.54) bulb.SetStateLabel("Hot");
        else if (intensity>0.22) bulb.SetStateLabel("Warm");
        else bulb.SetStateLabel("Spawn");
        chargeTime++;
    }

    void ReleaseGlass(int wave)
    {
        if (wave==0) A_StopSound(CHAN_WEAPON);
        A_StartSound("prism/wave",CHAN_AUTO);

        // Determine the actual origin of the expanding wave.
        Vector3 hub = pos+(7*cos(angle)-sin(angle),7*sin(angle)+cos(angle),60);
        if (LineTrace(angle,7,0,TRF_THRUACTORS,60))
            hub = pos+(0,0,60);

        let ring = PrismFront(Spawn("PrismFront",hub));
        if (!ring) return;

        ring.master = self;

        // Keep this wave's intended victim even if Prism changes targets or dies.
        ring.tracer = target;

        // Calculate a new inclination for every released wave.
        // Preserve the original downward tilt if no valid target exists.
        double waveTilt = -6.0;
        double aimYaw = angle;

        if (target && target.health > 0)
        {
            // Aim at the vertical centre of the target's collision box.
            Vector3 aimPoint = target.pos;
            aimPoint.z += target.height * 0.5;

            // Measure from the actual wave origin, not Prism's feet.
            Vector3 aimDelta = aimPoint - hub;
            double horizontal = aimDelta.xy.length();

            // Positive inclination rises; negative inclination falls.
            waveTilt = clamp(
                atan2(aimDelta.z, max(0.01,horizontal)),
                -MaxWaveTilt,
                MaxWaveTilt
            );

            // Orient the inclination toward the target's actual bearing.
            // The monster itself remains in its locked casting pose.
            if (horizontal > 0.01)
                aimYaw = atan2(aimDelta.y,aimDelta.x);
        }

        // All panes share the same inclined plane.
        double planeGradient = tan(waveTilt);

        for (int i=0;i<48;i++)
        {
            let pane = PrismPane(Spawn("PrismPane",hub));
            if (!pane) continue;

            double az = 7.5*i+2.5*wave;

            pane.angle = angle+az;
            pane.front = ring;

            // Angle of this pane relative to the direction of inclination.
            double relativeAz = pane.angle-aimYaw;

            // Project the plane's gradient onto this pane's travel direction.
            pane.slope = planeGradient*cos(relativeAz);

            // Match the visual orientation to the travelling plane.
            pane.pitch = atan2(-pane.slope,1.0);
            pane.roll = atan2(
                -planeGradient*sin(relativeAz),
                sqrt(1.0+pane.slope*pane.slope)
            );

            pane.scale = (0.1,0.1);
        }
    }

    States
    {
    Spawn:
        PRID ABCDEFGHIJK 6 A_Look;
        Loop;
    See:
        PRWK ABCDEFGHIJK 2 A_Chase;
        Loop;
    Melee:
        PRPN ABCD 3 A_FaceTarget;
        PRPN E 3 A_CustomMeleeAttack(random(6,14),"cantor/hit");
        PRPN FGHIJKL 3;
        Goto See;
    Missile:
        PRCS ABCDE 3 A_FaceTarget;
        PRCS F 2 { A_FaceTarget(); A_StartSound("prism/wind",CHAN_WEAPON); }
        PRCS GHIJKLM 2 A_FaceTarget;
        PRCS N 35 { LightGlass(); }
        PRCS N 22 { ReleaseGlass(0); }
        PRCS N 22 { ReleaseGlass(1); }
        PRCS N 10 { ReleaseGlass(2); }
        PRCS O 3 { DimGlass(); }
        PRCS PQRSTU 3;
        PRCS VW 4;
        Goto See;
    Pain:
        PRID A 4 { DimGlass(); A_StopSound(CHAN_WEAPON); A_Pain(); }
        Goto See;
    XDeath:
        PRID A 1
        {
            DimGlass(); A_StopSound(CHAN_WEAPON);
            A_NoBlocking();
            A_XScream();
            A_StartSound("prism/break",CHAN_BODY);
            TAAFragment.Scatter(self,"TAAGibDome",53,0);
            TAAFragment.Scatter(self,"TAAGibFist",39,72);
            TAAFragment.Scatter(self,"TAAGibHoof",9,144);
            TAAFragment.Scatter(self,"TAAGibPec",43,216);
            TAAFragment.Scatter(self,"TAAGibTail",24,288);
            for (int k=0; k<48; k++)
            {
                double az = frandom[TAAGibs](0,360);
                double forceXY = frandom[TAAGibs](1,6);
                A_SpawnParticle("91 0c 18",0,random[TAAGibs](9,19),frandom[TAAGibs](1.4,4),
                    0,0,0,frandom[TAAGibs](10,42),cos(az)*forceXY,sin(az)*forceXY,
                    frandom[TAAGibs](-2,6),0,0,-0.45);
            }
        }
        Stop;
    Death:
        PRDY A 3 { DimGlass(); A_StopSound(CHAN_WEAPON); A_Scream(); }
        PRDY BCDEFG 3;
        PRDY H 3 A_NoBlocking;
        PRDY IJKLMNOPQ 3;
        PRDY R -1;
        Stop;
    Raise:
        PRDY RQPONMLKJIHGFEDCBA 2;
        Goto See;
    }
}
