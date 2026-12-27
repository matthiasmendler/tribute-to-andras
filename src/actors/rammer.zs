// A visual anchor, not a second projectile. The Rammer owns all collision.
class RammerField : SinewGather {}

class TAARammer : Demon replaces Demon
{
    // Speed is in map units per tic. Acceleration and deceleration are per tic.
    const RushSpeed = 16.0;
    const LeapSpeedMultiplier = 2.0;
    const LeapContactTics = 6; // Dive frames E through J.
    const RushAcceleration = 2.0;
    const RushDeceleration = 2.0;
    const RushTurnSpeed = 12.0; // Degrees per steering update.
    const RushAbortAngle = 90.0;
    const AttackStartHeight = 32.0;
    const RushAbortHeight = 128.0;
    const RushAimInterval = 10;
    const RushTurnInterval = 5;
    const LedgeRollTics = 26; // 0.74 s including the final held pose
    const LedgeRollMinFallTics = 3;

    Default
    {
        Tag "Rammer";
        Health 300;
        GibHealth 65;
        Speed 2.8;
        MeleeRange 64;
        MaxTargetRange 1152;
        +MISSILEMORE
        Obituary "%o was run down by a Rammer.";
        HitObituary "%o was gored by a Rammer.";
    }

    int recoverUntil, rushTics, fallTics, rollUntil;
    bool running, falling, rolling, empowered, diving, airborne, spent, braking;
    double chargeSpeed, carrySpeed, heading;
    Vector2 aimOffset;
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
        falling = false;
        rolling = false;
        fallTics = 0;
        braking = false;
        diving = false;
        airborne = false;
        spent = false;
        bNoPain = false;
        bDontThrust = false;
        vel.xy = (0,0);
        ClearField();
    }

    bool UpdateRushAim(double firstSpeed, double topSpeed, double contactRadius = 0, int horizon = 105)
    {
        Vector2 rel = Vec2To(target);
        Vector2 drift = target.vel.xy;
        Vector3 aim;
        double ticks;
        [aim,ticks] = TAA_AttackPrediction.Predict(
            (0,0,0), (rel.x,rel.y,0), (drift.x,drift.y,0),
            firstSpeed, RushAcceleration, topSpeed, 0, horizon, 0, 1, contactRadius);
        if (ticks<0 && contactRadius>0) return false;
        aimOffset = aim.xy;
        return ticks>=0;
    }

    void SteerRush(bool launching = false)
    {
        if (aimOffset.lengthSquared()<=0.000001) return;
        double turn = deltaangle(heading,atan2(aimOffset.y,aimOffset.x));
        if (abs(turn)>RushAbortAngle)
            braking = true;
        else if (launching)
            heading += turn;
        else
            heading += clamp(turn,-RushTurnSpeed,RushTurnSpeed);
    }

    void PrepareLeap(double runSpeed, double topSpeed)
    {
        double contact = radius + target.radius;
        double leapSpeed = runSpeed*LeapSpeedMultiplier;
        double distance = Vec2To(target).length()-contact;
        double reach = LeapContactTics*leapSpeed;
        if (!diving)
        {
            // Start the four gathering frames while still running.
            if (distance>reach+4*runSpeed) return;
            diving = true;
            int lead = clamp(int(ceil((distance-reach)/runSpeed)),0,4);
            SetState((empowered ? FindState("VoidDive") : FindState("Dive")) + (4-lead));
        }
        if (frame<4) return;

        // Recheck at takeoff. A dodging target can escape during the gather.
        if (distance>reach || (pos.z>floorz+0.01 && !bOnMobj) || !CheckSight(target) ||
            !UpdateRushAim(leapSpeed,topSpeed*LeapSpeedMultiplier,contact,LeapContactTics))
        {
            diving = false;
            SetState(empowered ? FindState("VoidRun") : FindState("Charge"));
            return;
        }

        SteerRush(true);
        if (braking) return;
        airborne = true;
        chargeSpeed = leapSpeed;
        vel.z = 6.0;
    }

    bool CanStartAttack()
    {
        return target && target.health>0 && abs(target.pos.z-pos.z)<=AttackStartHeight;
    }

    void A_RammerChase()
    {
        // A rush can leave part of our collision box over a drop. Even a
        // step back onto the platform can still overlap the lower floor.
        bool savedDropoff = bDropoff;
        if (FloorZ - DropoffZ > MaxDropoffHeight) bDropoff = true;
        if (CanStartAttack()) A_Chase();
        else A_Chase(null,null);
        bDropoff = savedDropoff;
    }

    void LineUp()
    {
        if (!target || target.health<=0) return;
        UpdateRushAim(min(RushAcceleration,RushSpeed),RushSpeed);
        heading = aimOffset.lengthSquared()>0.000001 ? atan2(aimOffset.y,aimOffset.x) : angle;
        angle = heading;
    }

    void BeginRush()
    {
        if (!CanStartAttack() || !CheckSight(target))
        {
            SetStateLabel("Recover");
            return;
        }
        LineUp();
        bNoPain = true;
        bDontThrust = true;
        diving = false;
        airborne = false;
        spent = false;
        empowered = false;
        braking = false;
        rushTics = 0;
        falling = rolling = false;
        fallTics = 0;
        chargeSpeed = 0;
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
        if (falling) SetState(FindState("VoidFall")+int(frame));
        else if (rolling) SetState(FindState("VoidRoll")+int(frame));
        else if (diving) SetState(FindState("VoidDive")+int(frame));
        else SetState(FindState("VoidRun")+int(frame/2));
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

    void RecoverRush()
    {
        EndRush();
        A_StartSound("sinew/land",CHAN_BODY);
        SetStateLabel("Recover");
    }

    void Impact(Actor struck)
    {
        if (empowered)
        {
            EndRush();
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
        if (airborne)
        {
            // Spend the hit once. Keep the body ballistic even if a wall
            // stops its forward movement before its feet reach the floor.
            spent = true;
            carrySpeed = struck ? chargeSpeed*0.65 : 0;
            SetState(FindState("Dive")+10);
            return;
        }
        RecoverRush();
    }

    override void Tick()
    {
        Super.Tick();
        if (!running || health<=0) return;
        vel.xy = (0,0);
        // A drop during the run is not a horn dive. Gravity handles Z while
        // the substeps below carry the last running speed and heading.
        bool wasFalling = falling;
        falling = !airborne && pos.z > floorz+0.01 && !bOnMobj;
        bool finishedRoll = false;
        if (falling)
        {
            if (!wasFalling)
            {
                // Drops interrupt either the gathering frames or an earlier roll.
                diving = rolling = false;
                fallTics = 0;
                SetState(empowered ? FindState("VoidFall") : FindState("LedgeFall"));
            }
            fallTics++;
        }
        else if (wasFalling)
        {
            if (fallTics >= LedgeRollMinFallTics && !braking &&
                target && target.health > 0 && target.pos.z-pos.z <= RushAbortHeight)
            {
                rolling = true;
                rollUntil = level.time + LedgeRollTics;
                A_StartSound("sinew/land",CHAN_AUTO);
                SetState(empowered ? FindState("VoidRoll") : FindState("LedgeRoll"));
            }
            else
            {
                SetState(empowered ? FindState("VoidRun") : FindState("Charge"));
                finishedRoll = true;
            }
        }
        if (rolling && level.time >= rollUntil)
        {
            rolling = false;
            finishedRoll = true;
            SetState(empowered ? FindState("VoidRun") : FindState("Charge"));
        }
        if (!falling && !spent && (!target || target.health<=0 || target.pos.z-pos.z>RushAbortHeight))
            braking = true;
        if (airborne && vel.z <= 0 && (pos.z <= floorz+0.01 || bOnMobj))
        {
            if (empowered && !braking) { Impact(null); return; }
            EndRush();
            bNoPain = true;
            A_StartSound("sinew/land",CHAN_BODY);
            SetStateLabel("GetUp");
            return;
        }

        if (!spent && !braking && !empowered && InShout()) Ignite();
        if (!spent && !falling && (!rolling || braking))
        {
            double topSpeed = empowered ? RushSpeed*1.5 : RushSpeed;
            if (airborne) topSpeed *= LeapSpeedMultiplier;
            double nextSpeed = min(topSpeed,chargeSpeed+RushAcceleration);
            if (!braking)
            {
                bool wasAirborne = airborne;
                if (!airborne && !finishedRoll) PrepareLeap(nextSpeed,topSpeed);
                if (!braking && airborne==wasAirborne && rushTics>0)
                {
                    if (finishedRoll || rushTics%RushAimInterval==0) UpdateRushAim(nextSpeed,topSpeed);
                    if (finishedRoll || rushTics%RushTurnInterval==0) SteerRush();
                }
                if (!braking && airborne==wasAirborne) chargeSpeed = nextSpeed;
                rushTics++;
            }
            if (braking) chargeSpeed = max(0.0,chargeSpeed-RushDeceleration);
        }
        angle = heading;

        // Short steps prevent tunnelling past a player, a narrow doorway
        // or the thin end of a pressure wave.
        Vector2 direction = (cos(heading),sin(heading));
        double pace = spent ? carrySpeed : chargeSpeed;
        double travelLeft = pace;
        while (travelLeft>0.0001)
        {
            if (!spent && !braking && !empowered && travelLeft<pace && InShout()) Ignite();
            double stepLen = min(4.0,travelLeft);
            bool reachesAim = false;
            if (empowered && !braking)
            {
                double along = aimOffset.x*direction.x+aimOffset.y*direction.y;
                double across = aimOffset.x*direction.y-aimOffset.y*direction.x;
                if (along>=-0.001 && along<=stepLen && abs(across)<=0.001)
                {
                    reachesAim = true;
                    stepLen = max(0.0,along);
                }
            }

            Vector2 step = direction*stepLen;
            if (stepLen>0.0 && !TryMove(Vec2Offset(step.x,step.y),1))
            {
                if (spent) { carrySpeed = 0; return; }
                if (braking) { chargeSpeed = 0; break; }
                Impact(BlockingMobj);
                return;
            }
            if (!running || health<=0) return;
            if (reachesAim) { Impact(null); return; }
            // Keep the cached aim relative to the Rammer as it moves.
            aimOffset -= step;
            travelLeft -= stepLen;
        }
        if (braking && !airborne && chargeSpeed<=0.0)
        {
            RecoverRush();
            return;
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
        RMWA ABCDEFGHIJKLMNOP 2 { A_RammerChase(); }
        RMWB ABCDEFGHIJKLMNOP 2 { A_RammerChase(); }
        Loop;
    Melee:
        S3DA A 0 A_JumpIf(!CanStartAttack(),"See");
        S3DA AB 3 A_FaceTarget;
        S3DA C 4 A_FaceTarget;
        S3DA D 1 A_StartSound("sinew/swing",CHAN_BODY,0,0.75);
        S3DA E 2 A_CustomMeleeAttack(random(1,8)*3,"imp/melee");
        S3DA FG 5;
        S3DA H 4;
        Goto See;
    Missile:
        RAML A 0 A_JumpIf(!CanStartAttack(),"See");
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
    LedgeFall:
        RMFL ABCDEFGHIJKLMNO 4;
        Loop;
    VoidFall:
        RMVF ABCDEFGHIJKLMNO 4;
        Loop;
    LedgeRoll:
        RMRL ABC 2;
        RMRL D 1;
        RMRL EFG 2;
        RMRL H 1;
        RMRL IJK 2;
        RMRL L 1;
        RMRL MN 2;
        RMRL O -1;
        Stop;
    VoidRoll:
        RMVR ABC 2;
        RMVR D 1;
        RMVR EFG 2;
        RMVR H 1;
        RMVR IJK 2;
        RMVR L 1;
        RMVR MN 2;
        RMVR O -1;
        Stop;
    Dive:
        RMDV ABCDEFGHIJ 1;
        RMDV K -1;
        Stop;
    VoidDive:
        RMVX ABCDEFGHIJ 1;
        RMVX K -1;
        Stop;
    GetUp:
        RMUP A 6;
        RMUP BCDEFGHIJKLMNOPQRSTUV 2;
        RMUP V 0 { bNoPain = false; recoverUntil = level.time + 35; }
        Goto RestAfterRush;
    Recover:
        RAML E 2 { recoverUntil = level.time + 45; }
        RAML DCBA 2;
    RestAfterRush:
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
