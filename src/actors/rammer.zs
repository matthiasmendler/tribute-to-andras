// A visual anchor, not a second projectile. The Rammer owns all collision.
class RammerField : SinewGather {}

class TAARammer : Demon replaces Demon
{
    Default
    {
        Tag "Rammer";
        GibHealth 65;
        Speed 2.8;
        MeleeRange 64;
        MaxTargetRange 1152;
        +MISSILEMORE
        Obituary "%o was run down by a Rammer.";
        HitObituary "%o was gored by a Rammer.";
    }

    const RushSpeed = 16.0;
    const Runout = 256.0;
    int recoverUntil;
    bool running, empowered;
    double heading, remaining;
    RammerField field;

    void ClearField()
    {
        if (field) field.Destroy();
        field = null;
        A_StopSound(CHAN_BODY);
    }

    override void OnDestroy()
    {
        if (field) field.Destroy();
        Super.OnDestroy();
    }

    void EndRush()
    {
        running = false;
        bNoPain = false;
        bDontThrust = false;
        vel.xy = (0,0);
        ClearField();
    }

    // Solve |relative position + target velocity * t| = run speed * t.
    // A faster fleeing target has no intercept. Bound the fallback lead.
    Vector2 Intercept()
    {
        Vector2 rel = Vec2To(target);
        Vector2 drift = target.vel.xy;
        double a = drift.lengthSquared()-RushSpeed*RushSpeed;
        double b = 2.0*(rel.x*drift.x+rel.y*drift.y);
        double c = rel.lengthSquared();
        double disc = b*b-4.0*a*c;
        double ticks = min(18.0,rel.length()/RushSpeed);
        if (abs(a)<0.0001)
        {
            if (b < -0.0001) ticks = -c/b;
        }
        else if (disc>=0)
        {
            double first = (-b-sqrt(disc))/(2*a);
            double second = (-b+sqrt(disc))/(2*a);
            if (first>0) ticks = first;
            if (second>0 && (first<=0 || second<first)) ticks = second;
        }
        return rel+drift*min(96.0,ticks);
    }

    void LineUp()
    {
        if (!target || target.health<=0) return;
        Vector2 aim = Intercept();
        heading = atan2(aim.y,aim.x);
        remaining = aim.length();
        angle = heading;
    }

    void BeginRush()
    {
        if (!target || target.health<=0 || !CheckSight(target))
        {
            SetStateLabel("Recover");
            return;
        }
        LineUp();
        bNoPain = true;
        bDontThrust = true;
        empowered = false;
        running = true;
        vel.xy = (0,0);
        A_StartSound("demon/melee",CHAN_WEAPON);
    }

    bool InShout()
    {
        let it = ThinkerIterator.Create("CantorVoice");
        CantorVoice voice;
        while ((voice=CantorVoice(it.Next()))!=null)
        {
            Vector3 delta = voice.Vec3To(self)+(0,0,26);
            Vector3 axis = voice.axisDir;
            double axial = delta.x*axis.x+delta.y*axis.y+delta.z*axis.z;
            double lead = min(896.0,voice.elapsed*20.0);
            double tail = max(0.0,(voice.elapsed-voice.releaseAt)*20.0);
            if (lead<=tail || axial<=0 || axial>lead+radius || axial<tail-radius) continue;
            double rim = voice.BowlRadius(axial)+radius;
            Vector3 side = delta-axis*axial;
            if (side.lengthSquared()>rim*rim) continue;
            if (!voice.LineTrace(atan2(delta.y,delta.x),max(0.01,delta.length()-0.1),
                -atan2(delta.z,max(0.01,delta.xy.length())),TRF_THRUACTORS,0)) return true;
        }
        return false;
    }

    void Ignite()
    {
        empowered = true;
        SetState(FindState("VoidRun")+int(frame/2));
        field = RammerField(Spawn("RammerField",Vec3Offset(0,0,26)));
        if (field)
        {
            field.master = self;
            field.scale = (0.39,0.39);
            field.alpha = 0.80;
        }
        A_StartSound("sinew/vxcast",CHAN_WEAPON);
        A_StartSound("sinew/vxhum",CHAN_BODY,CHANF_LOOP,1.0,0.78);
    }

    void Impact(Actor struck)
    {
        EndRush();
        if (empowered)
        {
            let nova = SinewCollapse(Spawn("SinewCollapse",Vec3Offset(0,0,26)));
            if (nova)
            {
                nova.target = self;
                nova.ramBlast = true;
                nova.scale = (1.6,1.6);
                nova.A_StartSound("sinew/fold",CHAN_BODY);
            }
            A_Die('RammerBurst');
            return;
        }
        if (struck && struck.bShootable && struck.health>0)
            struck.DamageMobj(self,self,50,'RammerHorn',0,heading);
        A_StartSound("sinew/land",CHAN_BODY);
        SetStateLabel("Recover");
    }

    override void Tick()
    {
        Super.Tick();
        if (!running || health<=0) return;
        angle = heading;
        vel.xy = (0,0);
        // Keep the destination fixed. Short steps prevent tunnelling past a
        // player, a narrow doorway or the thin end of a pressure wave.
        double timeLeft = 1.0;
        while (timeLeft>0.0001)
        {
            if (!empowered && InShout()) Ignite();
            double left = remaining+(empowered ? 0.0 : Runout);
            if (left<=0.001) { Impact(null); return; }
            double rate = empowered ? RushSpeed*1.5 : RushSpeed;
            if (remaining<0 && !empowered) rate *= max(0.125,sqrt(left/Runout));
            double stepLen = min(min(4.0,rate*timeLeft),left);
            if (!TryMove(Vec2Offset(stepLen*cos(heading),stepLen*sin(heading)),0))
            {
                Impact(BlockingMobj);
                return;
            }
            if (!running || health<=0) return;
            remaining -= stepLen;
            timeLeft -= stepLen/rate;
            if (left-stepLen<=0.001) { Impact(null); return; }
        }
        if (empowered)
        {
            Vector3 hub = Vec3Offset(0,0,26);
            if (field) field.SetOrigin(hub,true);
            Actor trail = Spawn("SinewWake",hub);
            if (trail) trail.scale = (0.39,0.39);
        }
    }

    States
    {
    Spawn:
        S3DI ABCDCB 6 A_Look;
        Loop;
    See:
        S3DW AB 2 A_Chase;
        S3DW C 3 A_Chase;
        S3DW DEFGHI 2 A_Chase;
        S3DW J 3 A_Chase;
        S3DW KLMNOP 2 A_Chase;
        Loop;
    Melee:
        S3DA AB 3 A_FaceTarget;
        S3DA C 4 A_FaceTarget;
        S3DA D 1 A_StartSound("sinew/swing",CHAN_BODY,0,0.75);
        S3DA E 2 A_CustomMeleeAttack(random(1,8)*3,"imp/melee");
        S3DA FG 5;
        S3DA H 4;
        Goto See;
    Missile:
        RAML A 4 { A_FaceTarget(); A_StartSound("demon/sight",CHAN_VOICE); }
        RAML BCD 3 { LineUp(); }
        RAML E 4 { LineUp(); }
        RAML E 0 { BeginRush(); }
    Charge:
        RAMR ACEGIKMO 1;
        Loop;
    VoidRun:
        RAMV ACEGIKMO 1;
        Loop;
    Recover:
        RAML E 2 { recoverUntil = level.time + 45; }
        RAML DCBA 2;
        S3DI ABCDC 7 A_FaceTarget; // One second to recover before chasing or attacking.
        Goto See;
    Pain:
        S3DP A 2 A_Pain;
        S3DP B 5;
    PainRecovery:
        // Getting shot can interrupt the pose but cannot shorten the cooldown.
        TNT1 A 0 A_JumpIf(level.time >= recoverUntil, "See");
        S3DI A 1 A_FaceTarget;
        Loop;
    Death.RammerBurst:
        // Keep the source valid through the six-tic implosion.
        TNT1 A 9 A_NoBlocking;
        Stop;
    XDeath:
        S3DP A 1
        {
            EndRush();
            A_NoBlocking();
            A_XScream();
            A_StartSound("sinew/burst",CHAN_BODY);
            TAAFragment.Scatter(self,"TAAGibHorn",42,0);
            TAAFragment.Scatter(self,"TAAGibKnee",15,72);
            TAAFragment.Scatter(self,"TAAGibPlate",32,144);
            TAAFragment.Scatter(self,"TAAGibBoot",6,216);
            TAAFragment.Scatter(self,"TAAGibGauntlet",25,288);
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
        S3DD A 5 { EndRush(); A_Scream(); }
        S3DD B 4;
        S3DD C 3;
        S3DD D 2 A_NoBlocking;
        S3DD E 2;
        S3DD F 2 A_StartSound("sinew/land",CHAN_BODY,0,0.8);
        S3DD G 5;
        S3DD H -1;
        Stop;
    Raise:
        S3DD HGFEDCBA 4;
        Goto See;
    }
}
