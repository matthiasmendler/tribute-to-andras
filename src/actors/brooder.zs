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
    }

    CantorVoice throat;
    bool leftEgg;
    override int DamageMobj(Actor inflictor, Actor source, int damage, Name mod,
                            int flags = 0, double hitAngle = 0)
    {
        Actor attacker = inflictor;
        if (!attacker || attacker == self || Vec2To(attacker).Length() < 1) attacker = source;
        if (damage > 0 && attacker && attacker != self && !(flags & DMG_FORCED) &&
            abs(deltaangle(angle,AngleTo(attacker))) <= 90)
            damage = damage/2 + damage%2;
        return Super.DamageMobj(inflictor,source,damage,mod,flags,hitAngle);
    }

    void Quiet()
    {
        if (throat) throat.ReleaseVoice();
        throat = null;
    }

    void DefendNest()
    {
        Quiet();
        if (!target || target.health <= 0) return;
        A_FaceTarget();
        vel = (0,0,0);
        if (LineTrace(angle,30.1,0,TRF_THRUACTORS,24)) return;
        throat = CantorVoice(Actor.Spawn("CantorVoice",Vec3Offset(30*cos(angle),30*sin(angle),24)));
        if (throat) throat.OpenVoice(self,target);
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
        PAIN A 3 A_Chase;
        Loop;
    Missile:
        PAIN A 12 A_FaceTarget;
        PAIN B 20 DefendNest;
        PAIN C 10 LayEgg;
        PAIN B 64;
        PAIN A 16 Quiet;
        Goto See;
    Pain:
        PAIN A 3 Quiet;
        PAIN A 3 A_Pain;
        Goto See;
    Death:
        PAIN A 4 Quiet;
        PAIN A 5 A_Scream;
        PAIN A 4 A_NoBlocking;
        PAIN AAAAAA 3 A_FadeOut(0.18);
        Stop;
    }
}
