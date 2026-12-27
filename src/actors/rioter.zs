class CantorPressureFX : EventHandler
{
    double strength[MAXPLAYERS];
    double goal[MAXPLAYERS];
    int sustain[MAXPLAYERS];

    void RegisterHit(int slot, int loss)
    {
        if (slot < 0 || slot >= MAXPLAYERS || loss <= 0) return;
        double hitLevel = min(1.0, loss / 14.0);
        goal[slot] = max(goal[slot], hitLevel);
        sustain[slot] = 5;
    }

    // Project in screen-height units. Keep the four largest visible flight halos.
    bool SendLenses()
    {
        Vector4 glows[4];
        for (int j=0;j<4;j++) glows[j]=(0,0,0,0);
        Vector3 spots[4];
        for (int n=0;n<4;n++) spots[n]=(0,0,0);
        Actor eye = players[consoleplayer].camera;
        if (eye)
        {
            double yawDeg = eye.angle;
            double pitchDeg = eye.pitch;
            double stretch = level.pixelstretch;
            double eyeZ = eye.pos.z + eye.height*0.75;
            if (eye == players[consoleplayer].mo) eyeZ = players[consoleplayer].viewz;
            pitchDeg = atan2(sin(pitchDeg)*stretch,cos(pitchDeg));
            double focal = 0.66666667 / tan(clamp(players[consoleplayer].fov,10.0,170.0)*0.5);
            // The classic status bar shifts the centre of the 3D view.
            int vx, vy, vw, vh;
            [vx,vy,vw,vh] = Screen.GetViewWindow();
            double screenH = max(1.0,Screen.GetHeight());
            double centerX = (vx+0.5*vw-0.5*Screen.GetWidth())/screenH;
            double centerY = 0.5-(vy+0.5*vh)/screenH;
            double headFocal = focal*vw/max(1.0,Screen.GetWidth());
            // Separate slots keep casting heads from displacing Swarmer lenses.
            let bulbs = ThinkerIterator.Create("PrismCore");
            PrismCore bulb;
            while ((bulb = PrismCore(bulbs.Next())) != null)
            {
                if (bulb.radiance<0.015) continue;
                Vector3 v = eye.Vec3To(bulb);
                v.z = (v.z+eye.pos.z-eyeZ)*stretch;
                double forward = v.x*cos(yawDeg)+v.y*sin(yawDeg);
                double depth = forward*cos(pitchDeg)-v.z*sin(pitchDeg);
                if (depth<=10) continue;
                double zoom = headFocal/depth;
                double px = centerX+(v.x*sin(yawDeg)-v.y*cos(yawDeg))*zoom;
                double py = centerY+(v.z*cos(pitchDeg)+forward*sin(pitchDeg))*zoom;
                double radiusUV = min(0.135,5.6*zoom);
                if (abs(px)>1.8+radiusUV*5 || abs(py)>0.5+radiusUV*5) continue;
                if (!eye.CheckSight(bulb)) continue;
                int slot = 3;
                double weight = radiusUV*bulb.radiance;
                if (weight<=glows[slot].z*glows[slot].w) continue;
                while (slot>0 && weight>glows[slot-1].z*glows[slot-1].w)
                {
                    glows[slot]=glows[slot-1];
                    slot--;
                }
                glows[slot]=(px,py,radiusUV,bulb.radiance);
            }
            // The moving Rammer field shares the four existing lens slots.
            for (int passIndex=0;passIndex<2;passIndex++)
            {
                ThinkerIterator sources;
                if (passIndex==0) sources = ThinkerIterator.Create("SinewVoidBall");
                else sources = ThinkerIterator.Create("RammerField");
                Actor orb;
                while ((orb=Actor(sources.Next()))!=null)
                {
                    if (passIndex==0 && (!orb.bMissile || SinewVoidBall(orb).shotSpeed<=0)) continue;
                    Vector3 delta = eye.Vec3To(orb);
                    delta.z = (delta.z+eye.pos.z-eyeZ)*stretch;
                    double ahead = delta.x*cos(yawDeg)+delta.y*sin(yawDeg);
                    double depthZ = ahead*cos(pitchDeg)-delta.z*sin(pitchDeg);
                    if (depthZ<=10) continue;
                    double k = focal/depthZ;
                    double sx = (delta.x*sin(yawDeg)-delta.y*cos(yawDeg))*k;
                    double sy = (delta.z*cos(pitchDeg)+ahead*sin(pitchDeg))*k;
                    double lensSize = min(0.35,orb.scale.x*135.0*k);
                    if (lensSize<0.004 || lensSize<=spots[3].z || abs(sx)>1.8+lensSize || abs(sy)>0.5+lensSize) continue;
                    if (!eye.CheckSight(orb)) continue;
                    int idx = 3;
                    while (idx>0 && spots[idx-1].z<lensSize)
                    {
                        spots[idx]=spots[idx-1];
                        idx--;
                    }
                    spots[idx]=(sx,sy,lensSize);
                }
            }
        }
        PPShader.SetUniform4f("CantorCompression","prGlowA",glows[0]);
        PPShader.SetUniform4f("CantorCompression","prGlowB",glows[1]);
        PPShader.SetUniform4f("CantorCompression","prGlowC",glows[2]);
        PPShader.SetUniform4f("CantorCompression","prGlowD",glows[3]);
        PPShader.SetUniform3f("CantorCompression","sqLensA",spots[0]);
        PPShader.SetUniform3f("CantorCompression","sqLensB",spots[1]);
        PPShader.SetUniform3f("CantorCompression","sqLensC",spots[2]);
        PPShader.SetUniform3f("CantorCompression","sqLensD",spots[3]);
        return spots[0].z>0 || glows[0].w>0;
    }


    override void WorldTick()
    {
        for (int i=0; i<MAXPLAYERS; i++)
        {
            if (sustain[i] == 0 && strength[i] == 0) continue;
            if (!playeringame[i] || !players[i].mo || players[i].mo.health <= 0)
            {
                strength[i]=0;
                sustain[i]=0;
                goal[i]=0;
                continue;
            }
            if (sustain[i]>0)
            {
                strength[i] += (goal[i]-strength[i])*0.4;
                sustain[i]--;
                if (sustain[i]==0) goal[i]=0;
            }
            else
            {
                strength[i]*=0.76;
                if (strength[i]<0.012) strength[i]=0;
            }
        }
        double localLevel = strength[consoleplayer];
        bool hasOptics = SendLenses();
        PPShader.SetEnabled("CantorCompression",hasOptics || localLevel>0);
        PPShader.SetUniform1f("CantorCompression","cqLevel",localLevel);
        if (localLevel>0)
        {

            PPShader.SetUniform1f("CantorCompression","cqPhase",(level.time%15)*0.41887902);
        }
    }

    override void WorldUnloaded(WorldEvent e)
    {
        PPShader.SetEnabled("CantorCompression",false);
    }
}

// Each mesh advances one wavelength in three tics. Its 25 keyframes
// sample the flared profile every 40 units along the local +Z axis.
class CantorRipple : Actor
{
    Default
    {
        +NOINTERACTION
        +NOGRAVITY
        +NOBLOCKMAP
        RenderStyle "Add";
        Radius 1;
        Height 1;
        Alpha 0.21;
    }
    int phaseTic;
    States
    {
    Spawn:
        CQRI ABCDEFGHIJKLMNOPQRSTUVWXY 2 Bright;
        Stop;
    }
    override void Tick()
    {
        Super.Tick();
        phaseTic++;
        double travel = phaseTic*20.0;
        double heat = clamp(1.0-abs(travel-512.0)/360.0,0.0,1.0);
        alpha = (0.25 + 0.71*heat*heat)*clamp((905.0-travel)/205.0,0.0,1.0);
    }
}

class CantorFlare : Actor
{
    Default
    {
        +NOINTERACTION
        +NOGRAVITY
        +NOBLOCKMAP
        RenderStyle "Add";
        Radius 1;
        Height 1;
        Scale 0.16;
    }
    States
    {
    Spawn:
        CQGL A -1 Bright;
        Stop;
    }
    override void Tick()
    {
        Super.Tick();
        if (!master) Destroy();
    }
}

class CantorBell : CantorFlare
{
    Default { Scale 0.095; Alpha 0.32; }
    States
    {
    Spawn:
        CQGL B -1 Bright;
        Stop;
    }
}
class CantorCrest : CantorFlare
{
    Default { Scale 0.19; Alpha 0.48; }
    States
    {
    Spawn:
        CQGL C -1 Bright;
        Stop;
    }
}

class CantorVoice : Actor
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

    Vector3 axisDir;
    double rayYaw, rayPitch;
    int elapsed, releaseAt;
    Actor lamps[3];

    void OpenVoice(Actor singer, Actor foe)
    {
        master = singer;
        Vector3 aimDelta = Vec3To(foe);
        aimDelta.z += foe.height*0.5;
        rayYaw = atan2(aimDelta.y,aimDelta.x);
        rayPitch = -atan2(aimDelta.z,max(1.0,sqrt(aimDelta.x*aimDelta.x+aimDelta.y*aimDelta.y)));
        axisDir = (cos(rayYaw)*cos(rayPitch),sin(rayYaw)*cos(rayPitch),-sin(rayPitch));
        elapsed = 0;
        releaseAt = 104; // Match the CQVO hold and choir recording.
        A_StartSound("cantor/hymn",CHAN_VOICE,0,0.88,0.82);
    }
    void ReleaseVoice()
    {
        releaseAt = min(releaseAt,elapsed);
    }

    double BowlRadius(double d) { return 1.18 * BaseRadius(d); }

    double BaseRadius(double d)
    {
        if (d<64) return 4+3*d/64;
        if (d<128) return 7+7*(d-64)/64;
        if (d<256) return 14+24*(d-128)/128;
        if (d<384) return 38+50*(d-256)/128;
        if (d<512) return 88+78*(d-384)/128;
        if (d<640) return 166+90*(d-512)/128;
        if (d<768) return 256+80*(d-640)/128;
        return 336+64*(d-768)/128;
    }

    double PeakDamage(double d)
    {
        if (d<64) return 4+4*d/64;
        if (d<128) return 8+7*(d-64)/64;
        if (d<256) return 15+20*(d-128)/128;
        if (d<384) return 35+30*(d-256)/128;
        if (d<512) return 65+35*(d-384)/128;
        if (d<640) return 100-45*(d-512)/128;
        if (d<768) return 55-40*(d-640)/128;
        return 15*(896-d)/128;
    }

    // The same envelope as Pressure, sampled each tic for fast crossings.
    void ExciteSpheres(double leading, double trailing)
    {
        let balls = ThinkerIterator.Create("SinewVoidBall");
        SinewVoidBall orb;
        while ((orb = SinewVoidBall(balls.Next())) != null)
        {
            if (!orb.bMissile || orb.shotSpeed<=0) continue;
            Vector3 delta = Vec3To(orb);
            double axial = delta.x*axisDir.x + delta.y*axisDir.y + delta.z*axisDir.z;
            if (axial<=0 || axial>leading+orb.radius || axial<trailing-orb.radius || axial>=896) continue;
            Vector3 sideVec = delta - axisDir*axial;
            double rim = BowlRadius(axial)+orb.radius;
            if (sideVec.x*sideVec.x+sideVec.y*sideVec.y+sideVec.z*sideVec.z>rim*rim) continue;
            double xyDist = sqrt(delta.x*delta.x+delta.y*delta.y);
            double len3 = sqrt(xyDist*xyDist + delta.z*delta.z);
            if (LineTrace(atan2(delta.y,delta.x),max(0.01,len3-0.1),
                -atan2(delta.z,max(xyDist,0.01)),TRF_THRUACTORS,0)) continue;
            orb.Excite();
        }
    }

    // Carry fractional HP separately for each victim of this scream.
    Array<Actor> pressureTargets;
    Array<int> pressureRemainders;
    Array<int> pressureFeedback;

    int PressureIndex(Actor who)
    {
        for (int i=0;i<pressureTargets.Size();i++)
            if (pressureTargets[i]==who) return i;
        pressureTargets.Push(who);
        pressureRemainders.Push(50);
        pressureFeedback.Push(0);
        return pressureTargets.Size()-1;
    }

    // Sample once per active voice, using its expanding front and trailing edge.
    void ExciteSkulls(double leading, double trailing)
    {
        let skulls = ThinkerIterator.Create("TAASkull");
        TAASkull soul;
        while ((soul = TAASkull(skulls.Next())) != null)
        {
            Vector3 delta = Vec3To(soul);
            delta.z += soul.height*0.5;
            double axial = TAA_AttackPrediction.ScalarProduct(delta,axisDir);
            if (axial <= 0 || axial >= 896 || axial > leading+soul.radius ||
                axial < trailing-soul.radius) continue;
            if ((delta-axisDir*axial).Length() > BowlRadius(axial)+soul.radius) continue;
            if (!LineTrace(atan2(delta.y,delta.x),max(0.01,delta.Length()-0.1),
                -atan2(delta.z,max(delta.xy.Length(),0.01)),TRF_THRUACTORS,0))
                soul.HearWave();
        }
    }

    void Pressure(double leading, double trailing)
    {
        // Snapshot hits first. Death actions may change the blockmap.
        Array<Actor> recipients;
        Array<int> amounts;
        let it = BlockThingsIterator.Create(self,1056);
        while (it.Next())
        {
            Actor who = it.thing;
            if (!who || who == master || who.bIsMonster || !who.bShootable || who.health <= 0) continue;
            Vector3 delta = Vec3To(who);
            delta.z += who.height*0.5;
            double axial = delta.x*axisDir.x + delta.y*axisDir.y + delta.z*axisDir.z;
            if (axial <= 0 || axial < trailing || axial > leading || axial>=896) continue;
            Vector3 sideVec = delta - axisDir*axial;
            double radial = sqrt(sideVec.x*sideVec.x+sideVec.y*sideVec.y+sideVec.z*sideVec.z);
            double rim = BowlRadius(axial);
            double gap = max(0.0,radial-who.radius);
            if (gap > rim) continue;

            // Cast from the actual mouth to the target, through other actors.
            double xyDist = sqrt(delta.x*delta.x+delta.y*delta.y);
            double len3 = sqrt(xyDist*xyDist + delta.z*delta.z);
            if (LineTrace(atan2(delta.y,delta.x),max(0.01,len3-0.1),
                -atan2(delta.z,max(xyDist,0.01)),TRF_THRUACTORS,0)) continue;
            double shell = clamp((radial+who.radius)/rim,0.0,1.0);
            double power = PeakDamage(axial)*(0.48+0.52*shell*shell);
            int points = int(power/7.0 + 0.5);
            if (points<1 && power>=2) points=1;
            if (points>0)
            {
                recipients.Push(who);
                amounts.Push(points);
            }
        }
        for (int j=0; j<recipients.Size(); j++)
        {
            Actor victim = recipients[j];
            if (!victim || !victim.bShootable) continue;
            if (victim.player && amounts[j]>=5 && elapsed%10==0)
            {
                victim.A_StartSound("cantor/pressure",CHAN_ITEM,0,0.38,1.0);
            }
            int oldHP = victim.health;
            int listenerSlot = victim.player ? victim.PlayerNumber() : -1;
            int idx=PressureIndex(victim);
            int budgetHP=pressureRemainders[idx]+17*amounts[j];
            int dealtHP=budgetHP/100;
            pressureRemainders[idx]=budgetHP%100;
            if (dealtHP>0)
            {
                victim.DamageMobj(self,master,dealtHP,'CantorSonic',0,rayYaw);
                pressureFeedback[idx]=0;
                if (victim && victim.health<oldHP)
                    pressureFeedback[idx]=min(amounts[j],int(0.5+1.0*amounts[j]*(oldHP-victim.health)/dealtHP));
            }
            // Keep the original amplitude even on tiny hits with fractional carry.
            if (listenerSlot>=0 && victim && victim.health>0 && pressureFeedback[idx]>0)
            {
                let pressureFX = CantorPressureFX(EventHandler.Find("CantorPressureFX"));
                if (pressureFX) pressureFX.RegisterHit(listenerSlot,min(amounts[j],pressureFeedback[idx]));
            }
        }
    }

    void GlowAt(int slot, class<Actor> kind, Vector3 pt, bool activeNow)
    {
        if (!activeNow)
        {
            if (lamps[slot]) lamps[slot].Destroy();
            lamps[slot] = null;
            return;
        }
        if (!lamps[slot])
        {
            lamps[slot] = Actor.Spawn(kind,pt);
            if (lamps[slot]) lamps[slot].master = self;
        }
        if (lamps[slot]) lamps[slot].SetOrigin(pt,true);
    }

    override void Tick()
    {
        Super.Tick();
        if (!master || master.health <= 0) ReleaseVoice();
        if (elapsed < releaseAt && elapsed%3 == 0)
        {
            let pulse = Actor.Spawn("CantorRipple",pos);
            if (pulse)
            {
                pulse.angle = rayYaw;
                pulse.pitch = 90 + rayPitch;
            }
        }
        if (elapsed == releaseAt)
        {
            A_StopSound(CHAN_VOICE);
            A_StartSound("cantor/glass",CHAN_BODY,0,0.74);
        }
        double lead = min(896.0,elapsed*20.0);
        double tailDist = max(0.0,(elapsed-releaseAt)*20.0);
        if (lead>tailDist) ExciteSpheres(lead,tailDist);
        if (lead>tailDist && TAARioter(master)) ExciteSkulls(lead,tailDist);
        if (elapsed%5 == 0 && lead>tailDist) Pressure(lead,tailDist);
        FLineTraceData clipRay;
        double visibleLen = lead;
        if (lead>0 && LineTrace(rayYaw,lead,rayPitch,TRF_THRUACTORS,0,0,0,clipRay))
            visibleLen=max(0.0,clipRay.Distance-5);
        GlowAt(0,"CantorFlare",pos,elapsed<releaseAt);
        double bellDist = min(visibleLen,246.0);
        GlowAt(1,"CantorBell",pos+axisDir*bellDist,bellDist>60 && tailDist<bellDist);
        double hotDist = min(visibleLen,512.0+12*sin(elapsed*42.0));
        GlowAt(2,"CantorCrest",pos+axisDir*hotDist,hotDist>320 && tailDist<hotDist);
        if (visibleLen>tailDist+15 && elapsed%2==0)
        {
            for (int k=0;k<4;k++)
            {
                double d = frandom[CantorDust](tailDist,visibleLen);
                double phi = frandom[CantorDust](0,360);
                double span = BowlRadius(d);
                Vector3 lateral = (-sin(rayYaw),cos(rayYaw),0);
                Vector3 vertical = (cos(rayYaw)*sin(rayPitch),sin(rayYaw)*sin(rayPitch),cos(rayPitch));
                Vector3 dust = axisDir*d+(lateral*cos(phi)+vertical*sin(phi))*span;
                A_SpawnParticle("ff 83 07",SPF_FULLBRIGHT,10,frandom[CantorDust](0.7,2.4),0,
                    dust.x,dust.y,dust.z,axisDir.x*2.6,axisDir.y*2.6,axisDir.z*2.6+0.7,0,0,-0.12);
            }
        }
        elapsed++;
        if (elapsed>=releaseAt+46)
        {
            for (int j=0;j<3;j++) if (lamps[j]) lamps[j].Destroy();
            Destroy();
        }
    }
}

class TAARioter : ZombieMan replaces ZombieMan
{
    Default
    {
        Tag "Rioter";
        GibHealth 25;
        +NEVERTARGET
        +NOINFIGHTING
        Health 25;
        PainChance 85;
        Speed 1.5;
        MeleeRange 58;
        MaxTargetRange 880;
        Obituary "%o resonated with the Rioter.";
        HitObituary "%o got too close to the Rioter.";
        SeeSound "cantor/notice";
        ActiveSound "";
        AttackSound "cantor/hymn";
        DeathSound "cantor/fall";
        PainSound "cantor/hurt";
    }
    bool nextKick;
    CantorVoice song;
    Actor throat;

    void Hush()
    {
        if (song) song.ReleaseVoice();
        song = null;
        if (throat) throat.Destroy();
        throat = null;
        A_StopSound(CHAN_WEAPON);
    }

    void Inhale()
    {
        A_FaceTarget();
        if (frame==0)
        {
            Hush();
            A_StartSound("cantor/breath",CHAN_WEAPON,0,0.78);
        }
        double u = frame/11.0;
        double lunge = clamp((u-0.42)*1.72,0.0,1.0);
        double forwardDist = 13 - 3*sin(180*u) + 7*lunge;
        Vector3 pt = Vec3Offset(forwardDist*cos(angle),forwardDist*sin(angle),51.5-16*lunge*lunge);
        if (!throat)
        {
            throat = Actor.Spawn("CantorFlare",pt);
            if (throat) throat.master = self;
        }
        if (throat)
        {
            throat.SetOrigin(pt,true);
            throat.alpha = 0.1+0.89*u*u;
            double sizeGlow = 0.025+0.16*u*u;
            throat.scale = (sizeGlow,sizeGlow);
        }
        for (int j=0;j<4;j++)
        {
            double phi = frandom[CantorIn](0,360);
            double vz = frandom[CantorIn](-16,17);
            Vector3 speck = (22*cos(phi),22*sin(phi),vz);
            Vector3 rel = pt-pos+speck;
            A_SpawnParticle("ff 9e 12",SPF_FULLBRIGHT,8,1.25,0,
                rel.x,rel.y,rel.z,-speck.x/8,-speck.y/8,-speck.z/8);
        }
    }

    void Sing()
    {
        Hush();
        if (!target || target.health<=0) return;
        A_FaceTarget();
        if (LineTrace(angle,20.1,0,TRF_THRUACTORS,34.8)) return;
        Vector3 pt = Vec3Offset(20*cos(angle)+0.5*sin(angle),20*sin(angle)-0.5*cos(angle),34.8);
        song = CantorVoice(Actor.Spawn("CantorVoice",pt));
        if (song) song.OpenVoice(self,target);
    }

    States
    {
    Spawn:
        CQID ABCDEF 9 A_Look;
        Loop;
    See:
        CQWA A 3 A_Chase;
        CQWA B 4 A_Chase;
        CQWA C 3 A_Chase;
        CQWA D 4 A_Chase;
        CQWA E 3 A_Chase;
        CQWA F 4 A_Chase;
        CQWA G 3 A_Chase;
        CQWA H 4 A_Chase;
        CQWA I 3 A_Chase;
        CQWA J 4 A_Chase;
        CQWA K 3 A_Chase;
        CQWA L 4 A_Chase;
        CQWA M 3 A_Chase;
        CQWA N 4 A_Chase;
        CQWA O 3 A_Chase;
        CQWA P 4 A_Chase;
        CQWA Q 3 A_Chase;
        CQWA R 4 A_Chase;
        CQWA S 3 A_Chase;
        CQWB A 4 A_Chase;
        CQWB B 3 A_Chase;
        CQWB C 4 A_Chase;
        CQWB D 3 A_Chase;
        CQWB E 4 A_Chase;
        CQWB F 3 A_Chase;
        CQWB G 4 A_Chase;
        CQWB H 3 A_Chase;
        CQWB I 4 A_Chase;
        CQWB J 3 A_Chase;
        CQWB K 4 A_Chase;
        CQWB L 3 A_Chase;
        CQWB M 4 A_Chase;
        CQWB N 3 A_Chase;
        CQWB O 4 A_Chase;
        CQWB P 3 A_Chase;
        CQWB Q 4 A_Chase;
        CQWB R 3 A_Chase;
        CQWB S 4 A_Chase;
        Loop;
    Missile:
        CQIN A 5 { Inhale(); }
        CQIN B 4 { Inhale(); }
        CQIN C 5 { Inhale(); }
        CQIN D 4 { Inhale(); }
        CQIN E 3 { Inhale(); }
        CQIN F 4 { Inhale(); }
        CQIN G 3 { Inhale(); }
        CQIN H 4 { Inhale(); }
        CQIN I 2 { Inhale(); }
        CQIN J 2 { Inhale(); }
        CQIN K 2 { Inhale(); }
        CQIN L 2 { Inhale(); }
        CQVO A 5 { Sing(); }
        CQVO B 4;
        CQVO C 5;
        CQVO D 4;
        CQVO E 5;
        CQVO F 4;
        CQVO G 5;
        CQVO H 4;
        CQVO I 5;
        CQVO J 4;
        CQVO K 5;
        CQVO L 4;
        CQVO M 5;
        CQVO N 4;
        CQVO O 5;
        CQVO P 4;
        CQVO Q 5;
        CQVO R 4;
        CQVO S 5;
        CQVO T 4;
        CQVO U 5;
        CQVO V 4;
        CQVO W 5;
        CQEX A 3 { Hush(); }
        CQEX BCDEFGHI 4;
        Goto See;
    Melee:
        TNT1 A 0
        {
            nextKick = !nextKick;
            if (nextKick) return ResolveState("CantorPunch");
            return ResolveState("CantorKick");
        }
    CantorPunch:
        CQPU A 2 A_FaceTarget;
        CQPU B 2;
        CQPU C 2;
        CQPU D 2 A_FaceTarget;
        CQPU E 2;
        CQPU F 2;
        CQPU G 2 A_FaceTarget;
        CQPU H 1 A_StartSound("cantor/swish",CHAN_WEAPON);
        CQPU I 1;
        CQPU J 1;
        CQPU K 1;
        CQPU L 1 A_CustomMeleeAttack(random(1,2),"cantor/hit");
        CQPU M 1;
        CQPU N 1;
        CQPU O 2;
        CQPU P 2;
        CQPU Q 2;
        CQPU R 2;
        CQPU S 2;
        CQPU T 2;
        CQPU U 2;
        CQPU V 2;
        CQPU W 2;
        CQPU X 2;
        CQPU Y 2;
        Goto See;
    CantorKick:
        CQKI A 2 A_FaceTarget;
        CQKI B 2;
        CQKI C 2 A_FaceTarget;
        CQKI D 2;
        CQKI E 2 A_FaceTarget;
        CQKI F 2;
        CQKI G 2 A_StartSound("cantor/swish",CHAN_WEAPON);
        CQKI H 2;
        CQKI I 2;
        CQKI J 2 A_CustomMeleeAttack(random(1,3),"cantor/hit");
        CQKI K 2;
        CQKI L 2;
        CQKI M 2;
        CQKI N 2;
        CQKI O 2;
        CQKI P 2;
        CQKI Q 2;
        CQKI R 2;
        CQKI S 2;
        CQKI T 2;
        CQKI U 2;
        CQKI V 2;
        CQKI W 2;
        CQKI X 2;
        CQKI Y 2;
        Goto See;
    Pain:
        CQPN A 2 { Hush(); A_Pain(); }
        CQPN BC 2;
        Goto See;
    XDeath:
        CQPN A 1
        {
            Hush();
            A_NoBlocking();
            A_XScream();
            A_StartSound("cantor/hit",CHAN_BODY);
            TAAFragment.Scatter(self,"TAAGibBeak",49,0);
            TAAFragment.Scatter(self,"TAAGibArm",36,72);
            TAAFragment.Scatter(self,"TAAGibRibs",32,144);
            TAAFragment.Scatter(self,"TAAGibFoot",8,216);
            TAAFragment.Scatter(self,"TAAGibHand",31,288);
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
        CQDA A 3 { Hush(); A_Scream(); }
        CQDA BCDEFGHI 4;
        CQDA J 3 A_NoBlocking;
        CQDA KLMNOPQ 3;
        CQDB ABCDEF 3;
        CQDB G 4 A_StartSound("cantor/hit",CHAN_BODY);
        CQDB HIJKLMNOP 4;
        CQDB Q -1;
        Stop;
    Raise:
        CQDB QPONMLKJIHGFEDCBA 2;
        CQDA QPONMLKJIHGFEDCBA 2;
        Goto See;
    }
}


// The light actors are non-blocking and owned by the caster.
