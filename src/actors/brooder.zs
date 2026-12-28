// Both placed Lost Souls and eggs use the same flight controller.
class TAASkull : LostSoul replaces LostSoul
{
    Default
    {
        DamageFunction (50);
    }

    int flightAge, lastWave, exposure;
    bool charging, hatching;
    Vector3 course;

    void HearWave()
    {
        if (health <= 0 || hatching || lastWave == level.time+1) return;
        lastWave = level.time+1;
        if (++exposure < 10) return;
        exposure = 0;
        if (random[BrooderGrowth](1,10) != 1) return;

        // Test the adult hull without the old skull obstructing it.
        bool solidBefore = bSolid;
        bSolid = false;
        let adult = Actor.Spawn("TAABrooder",pos);
        if (!adult || !adult.TestMobjLocation())
        {
            bSolid = solidBefore;
            if (adult)
            {
                adult.ClearCounters();
                adult.Destroy();
            }
            return;
        }
        adult.CopyFriendliness(self,true);
        adult.target = target;
        adult.angle = angle;
        adult.ChangeTid(tid);
        adult.special = special;
        for (int j=0; j<5; j++) adult.args[j] = args[j];
        ClearCounters();
        Destroy();
    }

    void HaltRush()
    {
        charging = false;
        bSkullfly = false;
        vel = (0,0,0);
    }

    void GuideRush()
    {
        if (!target || target.health <= 0 || flightAge >= 105)
        {
            HaltRush();
            SetStateLabel("Recover");
            return;
        }
        double pace = min(16.0,2.0+flightAge*2.0);
        if (flightAge%5 == 0)
        {
            Vector3 delta = Vec3To(target);
            delta.z += (target.height-height)*0.5;
            Vector3 aim;
            double ticks;
            [aim,ticks] = TAA_AttackPrediction.Predict(
                (0,0,0),delta,target.vel,pace,2,16,0,105-flightAge,0,1,radius+target.radius);
            if (ticks < 0) aim = delta;
            if (aim.Length() > 0.001)
            {
                Vector3 desired = aim/aim.Length();
                if (flightAge == 0) course = desired;
                else
                {
                    double dotNow = clamp(TAA_AttackPrediction.ScalarProduct(course,desired),-1.,1.);
                    // Commit to the miss once the target slips behind.
                    if (dotNow >= cos(12)) course = desired;
                    else if (dotNow >= 0)
                    {
                        Vector3 side = desired-course*dotNow;
                        course = course*cos(12)+side*(sin(12)/side.Length());
                    }
                }
            }
        }
        vel = course*pace;
        angle = atan2(course.y,course.x);
        flightAge++;
    }

    void LaunchRush()
    {
        hatching = false;
        charging = true;
        bSkullfly = true;
        flightAge = 0;
        course = (cos(angle),sin(angle),0);
        A_StartSound("skull/melee",CHAN_VOICE);
        GuideRush();
    }

    override void Tick()
    {
        Super.Tick();
        if (health <= 0 || !charging) return;
        // Let native skull collision apply one hit and stop on walls.
        if (!bSkullfly)
        {
            HaltRush();
            SetStateLabel("Recover");
        }
        else GuideRush();
    }

    States
    {
    Egg:
        SKUL A 14 Bright;
        SKUL B 8 Bright { vel = (0,0,0); hatching = false; }
        Goto Missile;
    Missile:
        SKUL C 10 Bright A_FaceTarget;
        SKUL D 2 Bright LaunchRush;
    Rush:
        SKUL CD 3 Bright;
        Loop;
    Recover:
        SKUL A 12 Bright;
        Goto See;
    Pain:
        SKUL E 0 { hatching = false; HaltRush(); }
        Goto Super::Pain;
    Death:
        SKUL F 0 HaltRush;
        Goto Super::Death;
    }
}

class TAABrooder : PainElemental replaces PainElemental
{
    Default
    {
        Tag "Brooder";
        PainChance 42;
        -FLOAT
        +DROPOFF
        +NOGRAVITY
    }

    CantorVoice throat;
    bool leftEgg;

    const TurnPerTic = 1.5;
    const LowClearance = 128.0;
    const CruiseClearance = 192.0;
    const CruiseSpeed = 2.25;
    bool climbing, rooted, seesFoe;
    int nextCast, nextLook, nextProbe, slideUntil;
    double hoverPhase, slideSide, holdYaw;

    // Run before physics so knockback cannot carry a cast away from its mouth.
    override void Tick()
    {
        if (health > 0 && !bDormant)
        {
            if (rooted)
            {
                vel = (0,0,0);
                angle = holdYaw;
            }
            else FloatHeight();
        }
        Super.Tick();
    }

    void FloatHeight()
    {
        double gap = pos.z-floorz;
        double room = max(0.,ceilingz-floorz-height-4.);
        if (gap < LowClearance) climbing = true;
        if (gap >= CruiseClearance-0.1) climbing = false;
        hoverPhase += 2.;
        if (hoverPhase >= 720.) hoverPhase -= 720.;
        // Preserve the climb request under a low lintel. Resume on clearing it.
        double rise = 0;
        if (climbing || gap > CruiseClearance+6 || gap > room)
            rise = clamp((min(room,CruiseClearance)-gap)*0.15,-2.5,2.5);
        else
            rise = 0.095*sin(hoverPhase);
        vel.z += clamp(rise-vel.z,-0.22,0.22);
        vel.z = clamp(vel.z,-max(0.,gap),max(0.,room-gap));
    }

    bool HasFoe()
    {
        return target && target.health > 0 && target.bShootable;
    }

    void Glide()
    {
        if (!HasFoe())
        {
            target = null;
            vel.x = 0;
            vel.y = 0;
            seesFoe = false;
            nextLook = 0;
            SetStateLabel("Spawn");
            return;
        }

        double bearing = AngleTo(target);
        angle += clamp(deltaangle(angle,bearing),-TurnPerTic,TurnPerTic);
        double errorYaw = abs(deltaangle(angle,bearing));
        double distanceNow = Vec2To(target).Length();
        if (level.time >= nextLook)
        {
            nextLook = level.time+7;
            seesFoe = CheckSight(target);
        }
        // Keep the armored plate toward the foe while sliding across the lane.
        double forwardSpeed = seesFoe ? clamp((distanceNow-384.)/96.,-1.1,CruiseSpeed) : CruiseSpeed;
        double sideways = 0.85*sin(hoverPhase*0.5);
        if (level.time >= nextProbe)
        {
            nextProbe = level.time+8;
            double travelYaw = bearing+(forwardSpeed < 0 ? 180 : 0);
            if (LineTrace(travelYaw,radius+24,0,TRF_THRUACTORS,height*0.5))
            {
                slideSide = LineTrace(travelYaw+90,radius+36,0,TRF_THRUACTORS,height*0.5) ? -1 : 1;
                if (forwardSpeed < 0) slideSide = -slideSide;
                slideUntil = level.time+24;
            }
        }
        if (level.time < slideUntil)
        {
            forwardSpeed = 0;
            sideways = slideSide*CruiseSpeed;
        }
        Vector2 wanted = AngleToVector(bearing,forwardSpeed)+AngleToVector(bearing+90,sideways);
        vel.x += clamp(wanted.x-vel.x,-0.12,0.12);
        vel.y += clamp(wanted.y-vel.y,-0.12,0.12);

        if (level.time < nextCast || !seesFoe || errorYaw > 5 ||
            Vec3To(target).Length() > 840) return;
        // Finish a climb first when there is headroom, with a fallback for
        // blocked vertical movement in crowded fights.
        if (climbing && vel.z > 0.15 && ceilingz-pos.z-height > 6 && level.time < nextCast+105) return;
        if (!CheckSight(target))
        {
            seesFoe = false;
            return;
        }
        holdYaw = angle;
        rooted = true;
        vel = (0,0,0);
        SetStateLabel("Missile");
    }

    override int DamageMobj(Actor inflictor, Actor source, int damage, Name mod,
                            int flags, double hitAngle)
    {
        Actor attacker = inflictor;
        if (!attacker || attacker == self || Vec2To(attacker).Length() < 1) attacker = source;
        if (damage > 0 && attacker && attacker != self && !(flags & DMG_FORCED) &&
            abs(deltaangle(angle,AngleTo(attacker))) <= 90)
            damage = damage/2 + damage%2;
        return Super.DamageMobj(inflictor,source,damage,mod,flags,hitAngle);
    }

    void WakeFlight()
    {
        nextCast = level.time+42;
        nextLook = 0;
        Glide();
    }

    void Quiet()
    {
        if (throat) throat.ReleaseVoice();
        throat = null;
        rooted = false;
        nextCast = level.time+70;
        nextLook = 0;
    }

    void DefendNest()
    {
        // The player can dodge behind the plate during the windup.
        if (!HasFoe() || abs(deltaangle(holdYaw,AngleTo(target))) > 10 ||
            !CheckSight(target) || LineTrace(holdYaw,30.1,0,TRF_THRUACTORS,24))
        {
            Quiet();
            SetStateLabel("Pursue");
            return;
        }
        throat = CantorVoice(Actor.Spawn("CantorVoice",Vec3Offset(30*cos(angle),30*sin(angle),24)));
        if (throat) throat.OpenVoice(self,target);
        else
        {
            Quiet();
            SetStateLabel("Pursue");
        }
    }

    void LayEgg()
    {
        if (!throat || !target || target.health <= 0) return;
        let it = ThinkerIterator.Create("TAASkull");
        int count = 0;
        while (it.Next() != null) if (++count >= 21) return;

        // Walk the hull out behind the parent, including thin wall checks.
        let egg = TAASkull(Actor.Spawn("TAASkull",pos));
        if (!egg) return;
        Vector2 stepBack = AngleToVector(angle+180,12);
        bool solidBefore = bSolid;
        bSolid = false;
        egg.bNoTeleport = true;
        bool fits = true;
        for (int j=0; j<6; j++)
        {
            if (!egg.TryMove(egg.pos.xy+stepBack,0))
            {
                fits = false;
                break;
            }
        }
        bSolid = solidBefore;
        egg.bNoTeleport = false;
        if (!fits || !egg.TestMobjLocation())
        {
            egg.ClearCounters();
            egg.Destroy();
            return;
        }
        egg.CopyFriendliness(self,true);
        egg.target = target;
        egg.angle = angle+180;
        egg.hatching = true;
        // Drift out of the parent's collision column before turning to charge.
        leftEgg = !leftEgg;
        Vector2 drift = AngleToVector(angle+(leftEgg ? 90 : -90),7);
        egg.vel = (drift.x,drift.y,-2);
        egg.SetStateLabel("Egg");
    }

    States
    {
    Spawn:
        PAIN A 10 A_Look;
        Loop;
    See:
        PAIN A 1 WakeFlight;
    Pursue:
        PAIN A 1 Glide;
        Loop;
    Missile:
        PAIN A 12;
        PAIN B 20 DefendNest;
        PAIN C 10 LayEgg;
        PAIN B 74;
        PAIN A 1 Quiet;
        Goto Pursue;
    Pain:
        PAIN A 3 Quiet;
        PAIN A 3 A_Pain;
        Goto Pursue;
    Death:
        PAIN A 4 Quiet;
        PAIN A 5 A_Scream;
        PAIN A 4 A_NoBlocking;
        PAIN AAAAAA 3 A_FadeOut(0.18);
        Stop;
    }
}
