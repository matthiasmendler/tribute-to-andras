class SinewDamageConfig : Object
{
    // Direct impact damage
    const ImpactBaseDamage = 4;
    const ImpactGrowthDamage = 16.0;

    // Normal collapse explosion
    const CollapseBaseDamage = 24;
    const CollapseRadius = 128;

    // Rioter synergy
    const ResonanceBonusDamage = 32.0;
    const ResonanceMaxExposure = 28;
    const ResonanceGrowthMultiplier = 8.0;
    const ResonanceMaxExtraGrowth = 1.0;
    const ResonanceChargeDuration = 8;

    // Rammer synergy
    const RamDamageMultiplier = 1.50;
    const RamRadiusMultiplier = 1.75;

    // Visual multipliers
    const CollapseVisualBonusDivisor = 64.0;
    const RamVisualMultiplier = 2.0;
    const ResonanceVisualBonus = 0.5;
}


class SinewGather : Actor
{
    Default
    {
        +NOGRAVITY
        +NOCLIP
        +NOBLOCKMAP
        +THRUACTORS
        Radius 1;
        Height 1;
        RenderStyle "Translucent";
        Scale 0.001;
        Alpha 0;
    }

    States
    {
    Spawn:
        VXOR ABCDEFGHIJKLMNOP 1 Bright;
        Loop;
    }

    override void Tick()
    {
        Super.Tick();
        if (!master || master.health <= 0)
            Destroy();
    }
}


class SinewWake : Actor
{
    Default
    {
        +NOGRAVITY
        +NOINTERACTION
        RenderStyle "Add";
        Alpha 0.58;
        Scale 0.16;
    }

    States
    {
    Spawn:
        VXTR ABCDEFGH 1 Bright;
        Stop;
    }
}


class SinewCollapse : Actor
{
    int extraPower;
    bool ramBlast;

    Default
    {
        +NOGRAVITY
        +NOBLOCKMAP
        +NOCLIP
        +THRUACTORS
        Radius 1;
        Height 1;
        RenderStyle "Translucent";
        Alpha 1;
        Scale 0.8;
    }

    States
    {
    Spawn:
        VXCX ABCDEF 1 Bright;
        VXCX G 1 Bright
        {
            scale = (1.65,1.65) *
                (ramBlast
                    ? SinewDamageConfig.RamVisualMultiplier
                    : 1.0 + extraPower /
                        SinewDamageConfig.CollapseVisualBonusDivisor);

            A_StartSound("sinew/nova",CHAN_WEAPON);

            if (ramBlast)
            {
                A_Explode(
                    int(SinewDamageConfig.CollapseBaseDamage *
                        SinewDamageConfig.RamDamageMultiplier),
                    int(SinewDamageConfig.CollapseRadius *
                        SinewDamageConfig.RamRadiusMultiplier),
                    XF_HURTSOURCE
                );
            }
            else
            {
                A_Explode(
                    SinewDamageConfig.CollapseBaseDamage + extraPower,
                    SinewDamageConfig.CollapseRadius,
                    XF_HURTSOURCE
                );
            }
        }
        VXCX HIJKLM 1 Bright;
        VXCX NOPQRSTUV 2 Bright;
        Stop;
    }
}


class SinewVoidBall : Actor
{
    int chargeTime, exposure;
    bool insideWave;
    bool charged;

    // Flight parameters
    const CollapseDelay = 6;
    const SweepDegrees = 60.0;
    const LaunchSpeed = 16.0;
    const GainPerTic = 1.0;
    const TopSpeed = 28.0;

    int flightAge, flightTicks;
    double shotSpeed, growth, bendRadius;
    Vector3 endPoint, bendAxis;

    void Excite()
    {
        if (!charged)
        {
            charged = true;
            SetStateLabel("Resonant");
        }

        insideWave = true;
        chargeTime = SinewDamageConfig.ResonanceChargeDuration;
    }

    double ResonanceFraction()
    {
        return double(exposure) /
            SinewDamageConfig.ResonanceMaxExposure;
    }

    double MaximumGrowth()
    {
        return 1.0 + ResonanceFraction() *
            SinewDamageConfig.ResonanceMaxExtraGrowth;
    }

    double Travel(int t)
    {
        int n = min(
            t,
            int(ceil((TopSpeed-LaunchSpeed)/GainPerTic))
        );

        return n*LaunchSpeed
            + n*(n-1)*0.5*GainPerTic
            + (t-n)*TopSpeed;
    }

    Vector3 ArcPoint(int t)
    {
        if (t <= 0)
            return (0,0,0);

        if (t >= flightTicks)
            return endPoint;

        double u = Travel(t)/Travel(flightTicks);

        if (bendRadius <= 0)
            return endPoint*u;

        double halfArc = SweepDegrees*0.5;
        double theta = (2*u-1)*halfArc;

        return endPoint*
            (0.5+0.5*sin(theta)/sin(halfArc))
            + bendAxis*
            (bendRadius*(cos(theta)-cos(halfArc)));
    }

    bool BlockedRay(Vector3 src, Vector3 dst)
    {
        Vector3 d = dst-src;

        if (d.length() < 0.001)
            return false;

        return LineTrace(
            atan2(d.y,d.x),
            d.length(),
            -atan2(d.z,d.xy.length()),
            TRF_ABSPOSITION|TRF_THRUACTORS,
            src.z,
            src.x,
            src.y
        );
    }

    // Probe the growing orb at release only.
    // Sample the same timed curve as Tick.
    bool ClearArc()
    {
        Vector3 prevPt = pos;
        int countSteps = min(flightTicks,12);

        for (int j=1; j<=countSteps; j++)
        {
            int t = j*flightTicks/countSteps;
            Vector3 nextPt = pos+ArcPoint(t);
            Vector3 d = nextPt-prevPt;

            double mult = 1.0+double(t)/flightTicks;
            double yawSide = atan2(d.y,d.x)+90;

            Vector3 sideVec = (
                cos(yawSide)*6*mult,
                sin(yawSide)*6*mult,
                0
            );

            Vector3 topOff = (0,0,8*mult);
            Vector3 midOff = topOff*0.5;

            if (
                BlockedRay(prevPt+midOff,nextPt+midOff)
                || BlockedRay(prevPt+topOff,nextPt+topOff)
                || BlockedRay(prevPt,nextPt)
                || BlockedRay(
                    prevPt+midOff+sideVec,
                    nextPt+midOff+sideVec
                )
                || BlockedRay(
                    prevPt+midOff-sideVec,
                    nextPt+midOff-sideVec
                )
            )
                return false;

            prevPt = nextPt;
        }

        return true;
    }

    // When pursuit has no solution, lead by one
    // ordinary flight at the current range.
    // Freeze that point, then time the actual trip.
    int TripTicks(Vector3 offsetToAim, double sweep)
    {
        double needed = offsetToAim.length() *
            TAA_AttackPrediction.ArcFactor(sweep);

        int n = max(1,int(ceil(needed/TopSpeed)));

        while (Travel(n)<needed)
            n++;

        return n;
    }

    override int SpecialMissileHit(Actor other)
    {
        // Only the intended victim may overlap
        // the timed blast point.
        if (other == tracer)
            return 1;

        return -1;
    }

    bool PlanShot(Vector3 here, Vector3 drift, double sweep)
    {
        Vector3 aim;
        double ticks;

        [aim,ticks] = TAA_AttackPrediction.Predict(
            (0,0,0),
            here,
            drift,
            LaunchSpeed,
            GainPerTic,
            TopSpeed,
            sweep,
            112,
            CollapseDelay
        );

        if (ticks < 0)
        {
            endPoint = here+drift*
                (TripTicks(here,sweep)+CollapseDelay);

            flightTicks = TripTicks(endPoint,sweep);
        }
        else
        {
            flightTicks = max(1,int(ticks+0.5));

            // Quantize time and position together
            // to match the damage tic.
            endPoint = aim+drift*(flightTicks-ticks);
        }

        bendRadius = 0;
        double span = endPoint.length();

        if (sweep == 0 || span < 0.01)
            return true;

        double az = atan2(endPoint.y,endPoint.x);

        Vector3 sideways = (-sin(az),cos(az),0);

        Vector3 upward = (
            -cos(az)*endPoint.z,
            -sin(az)*endPoint.z,
            endPoint.xy.length()
        );

        upward = upward/span;
        bendRadius = span/(2*sin(sweep*0.5));

        // Upright, then alternate left and right
        // down to horizontal.
        for (int i=0; i<=12; i++)
        {
            int tilt = ((i+1)/2)*15;

            if (i%2 == 0)
                tilt = -tilt;

            bendAxis = upward*cos(tilt)
                + sideways*sin(tilt);

            if (ClearArc())
                return true;
        }

        return false;
    }

    Default
    {
        Projectile;
        +NOGRAVITY
        Radius 6;
        Height 8;
        Speed 8;
        Damage SinewDamageConfig.ImpactBaseDamage;
        RenderStyle "Translucent";
        Alpha 1;
        Scale 0.175;
    }

    void Launch(Actor caster, Actor victim, Vector2 reach)
    {
        target = caster;
        tracer = victim;
        angle = caster.angle;

        // Sweep out from the body so the extended
        // claw can't fire through cover.
        for (int j=0; j<8; j++)
        {
            if (!TryMove(
                Vec2Offset(reach.x/8,reach.y/8),1
            ))
            {
                if (bMissile)
                    ExplodeMissile();

                return;
            }
        }

        // Aim the full-size orb's centre at the torso.
        Vector3 here = Vec3To(victim);
        here.z += victim.height*0.5-8;

        // If every arc is obstructed, throw directly
        // and let cover take the hit.
        if (!PlanShot(here,victim.vel,SweepDegrees))
            PlanShot(here,victim.vel,0);

        shotSpeed = LaunchSpeed;

        A_StartSound(
            "sinew/vxhum",
            CHAN_BODY,
            CHANF_LOOP,
            1.0,
            0.78,
            frandom(0.94,1.06)
        );
    }

    override void Tick()
    {
        if (bMissile && shotSpeed > 0)
        {
            if (insideWave)
            {
                exposure = min(
                    SinewDamageConfig.ResonanceMaxExposure,
                    exposure+1
                );

                insideWave = false;
            }

            if (charged && chargeTime <= 0)
            {
                charged = false;
                SetStateLabel("Spawn");
            }

            double fractionGrown = min(
                growth,
                MaximumGrowth()
            );

            double mult = 1.0+fractionGrown;

            scale = (0.175*mult,0.175*mult);
            A_SetSize(6*mult,8*mult,false);

            // Direct projectile impact damage.
            SetDamage(
                SinewDamageConfig.ImpactBaseDamage
                + int(
                    SinewDamageConfig.ImpactGrowthDamage
                    * fractionGrown+0.5
                )
            );

            vel = ArcPoint(flightAge+1)
                - ArcPoint(flightAge);

            shotSpeed = max(0.001,vel.length());
            angle = atan2(vel.y,vel.x);

            Actor vapor = Actor.Spawn("SinewWake",pos);

            if (vapor)
                vapor.scale = (0.16*mult,0.16*mult);
        }

        Super.Tick();

        if (bMissile && shotSpeed > 0)
        {
            flightAge++;

            // Charge alters growth, never the
            // programmed time of arrival.
            double growthMultiplier = chargeTime > 0
                ? SinewDamageConfig.ResonanceGrowthMultiplier
                : 1.0;

            growth = min(
                MaximumGrowth(),
                growth+growthMultiplier/flightTicks
            );

            growth = max(
                growth,
                MaximumGrowth()*flightAge/flightTicks
            );

            if (chargeTime > 0)
                chargeTime--;

            if (flightAge >= flightTicks)
            {
                double resonance = ResonanceFraction();

                double visualMult = 1.0 + resonance *
                    SinewDamageConfig.ResonanceVisualBonus;

                scale = (0.35,0.35)*visualMult;

                A_StopSound(CHAN_BODY);

                let burstFX = SinewCollapse(
                    Actor.Spawn("SinewCollapse",pos)
                );

                if (burstFX)
                {
                    burstFX.target = target;

                    // Rioter synergy explosion damage.
                    burstFX.extraPower = int(
                        SinewDamageConfig.ResonanceBonusDamage
                        * resonance+0.5
                    );

                    burstFX.scale =
                        burstFX.scale*visualMult;

                    burstFX.A_StartSound(
                        "sinew/fold",
                        CHAN_BODY
                    );
                }

                Destroy();
            }
        }
    }

    States
    {
    Spawn:
        VXOR ABCDEFGHIJKLMNOP 1 Bright;
        Loop;

    Resonant:
        VXAU ABCDEFGHIJ 1 Bright;
        Loop;

    Death:
        VXIM A 1 Bright
        {
            shotSpeed = 0;
            vel = (0,0,0);
            bNoGravity = true;

            A_StopSound(CHAN_BODY);
            A_StartSound("sinew/vxhit",CHAN_WEAPON);

            scale = scale*1.6;
        }
        VXIM BCDEFGH 1 Bright;
        Stop;
    }
}


class SinewIrisGlow : Actor
{
    Default
    {
        +NOINTERACTION
        +NOGRAVITY
        +NOBLOCKMAP
        RenderStyle "Add";
        Alpha 0;
        Scale 0.1;
        Radius 1;
        Height 1;
    }

    States
    {
    Spawn:
        SVIG A 1 Bright;
        Loop;
    }

    override void Tick()
    {
        Super.Tick();

        if (!master || master.health <= 0)
            Destroy();
    }
}


class SinewCitronFlash : Actor
{
    Default
    {
        +NOGRAVITY
        +NOCLIP
        +NOBLOCKMAP
        +THRUACTORS
        Radius 1;
        Height 1;
        RenderStyle "Add";
        Alpha 1;
        Scale 0.165;
    }

    States
    {
    Spawn:
        SQGL ABCDEFGH 1 Bright;
        Stop;
    }
}


class SinewGaze : SpotLight
{
    Default
    {
        DynamicLight.SpotInnerAngle 4;
        DynamicLight.SpotOuterAngle 87;
    }

    override void BeginPlay()
    {
        Super.BeginPlay();

        args[0] = 51;
        args[1] = 7;
        args[2] = 103;
        args[3] = 68;
    }

    override void Tick()
    {
        if (!master || master.health <= 0)
            Destroy();
    }
}


class SinewVoidCaster : DoomImp
{
    Actor gazeLamp, heldVoid;
    Actor irisLeft, irisRight;
    int flashTicks;
    Actor releaseLight;

    Vector3 EyeHalfSpan(int poseIdx)
    {
        switch (poseIdx)
        {
        case 0: return (0.178,3.650,-0.993);
        case 1: return (0.146,3.650,-0.997);
        case 2: return (0.111,3.650,-1.002);
        case 3: return (0.078,3.650,-1.005);
        case 4: return (1.188,3.468,-0.909);
        case 5: return (1.468,3.211,-1.392);
        case 6: return (0.817,3.195,-1.929);
        case 7: return (-0.559,2.974,-2.237);
        case 8: return (-1.456,2.585,-2.250);
        case 9: return (-2.043,2.195,-2.176);
        case 10: return (-2.269,2.134,-1.981);
        case 11: return (-2.456,2.212,-1.602);
        case 12: return (-2.484,2.361,-1.318);
        case 13: return (-1.751,3.014,-1.304);
        case 14: return (-0.671,3.494,-1.253);
        case 15: return (-0.124,3.625,-1.048);
        case 16: return (0.162,3.649,-0.976);
        case 17: return (0.184,3.647,-0.985);
        case 18: return (0.315,3.643,-0.948);
        case 19: return (0.587,3.620,-0.886);
        case 20: return (-0.567,3.565,-1.157);
        case 21: return (-1.565,3.166,-1.269);
        case 22: return (-2.253,2.655,-1.222);
        case 23: return (-0.861,3.464,-1.256);
        case 24: return (1.436,3.390,-0.747);
        case 25: return (2.599,2.558,-0.488);
        case 26: return (1.799,3.204,-0.650);
        case 27: return (0.546,3.625,-0.953);
        case 28: return (-0.542,3.613,-0.831);
        case 29: return (0.383,3.638,-1.005);
        }

        return (0,3.65,-1);
    }

    void ClearIris()
    {
        if (irisLeft)
            irisLeft.Destroy();

        if (irisRight)
            irisRight.Destroy();

        irisLeft = null;
        irisRight = null;
    }

    Actor PlaceIris(
        Actor glint,
        Vector3 whereEye,
        double amount
    )
    {
        if (!glint)
        {
            glint = Actor.Spawn("SinewIrisGlow",whereEye);

            if (!glint)
                return null;

            glint.master = self;
        }

        glint.SetOrigin(whereEye,true);
        glint.alpha = amount;

        double sizeEye = 0.054+0.103*amount;
        glint.scale = (sizeEye,sizeEye);

        return glint;
    }

    // Local origins from the two eye surfaces.
    // Yaw and pitch follow chest rotation.
    Vector3, Vector2 ChestPose(int idx)
    {
        switch (idx)
        {
        case 0: return (8.284,-1.995,42.776), (0.0,6.0);
        case 1: return (8.373,-1.995,42.515), (-0.017,8.053);
        case 2: return (8.449,-1.995,42.248), (-0.019,10.11);
        case 3: return (8.517,-1.995,41.979), (-0.028,12.168);
        case 4: return (7.174,-0.201,44.2), (-12.346,-8.413);
        case 5: return (7.07,0.421,42.042), (-14.684,-11.884);
        case 6: return (7.568,2.042,40.125), (-4.435,-7.037);
        case 7: return (7.857,4.016,39.471), (12.456,5.948);
        case 8: return (7.272,4.783,39.683), (25.548,13.291);
        case 9: return (6.59,4.69,39.048), (35.424,18.614);
        case 10: return (6.123,4.194,38.386), (39.619,19.942);
        case 11: return (5.603,3.451,37.693), (44.242,17.676);
        case 12: return (5.441,2.04,36.424), (44.234,16.324);
        case 13: return (6.622,0.508,36.482), (28.908,14.418);
        case 14: return (7.6,-0.932,38.332), (10.837,13.317);
        case 15: return (7.955,-1.551,40.338), (3.363,10.981);
        case 16: return (8.244,-1.941,42.158), (-0.054,7.451);
        case 17: return (8.209,-1.954,43.306), (0.305,4.367);
        case 18: return (7.946,-1.513,44.035), (-0.675,0.432);
        case 19: return (7.613,-0.874,44.476), (-4.146,-2.932);
        case 20: return (7.596,-0.585,41.339), (9.003,11.437);
        case 21: return (4.955,2.593,40.804), (26.94,4.286);
        case 22: return (2.725,4.395,40.77), (41.908,-0.664);
        case 23: return (7.232,0.169,41.926), (16.526,1.034);
        case 24: return (12.791,-5.326,38.035), (-21.335,24.08);
        case 25: return (12.244,-7.543,34.509), (-42.48,40.407);
        case 26: return (11.76,-6.403,36.531), (-27.443,29.722);
        case 27: return (9.272,-3.414,41.055), (-6.935,13.186);
        case 28: return (6.286,-0.42,45.587), (16.018,-18.065);
        case 29: return (8.518,-2.461,41.979), (-4.409,12.189);
        }

        return (8.28,-2.0,42.78), (0.0,6.0);
    }

    int PoseNumber(State poseState)
    {
        if (poseState == null)
            return 4;

        if (poseState.sprite == GetSpriteIndex('S3DI'))
            return poseState.frame;

        if (poseState.sprite == GetSpriteIndex('S3DW'))
            return 4+poseState.frame;

        if (poseState.sprite == GetSpriteIndex('S3DA'))
            return 20+poseState.frame;

        if (poseState.sprite == GetSpriteIndex('S3DP'))
            return 28+poseState.frame;

        return 4;
    }

    void TrackGaze()
    {
        if (health <= 0 || !bShootable || CurState == null)
        {
            ClearIris();
            flashTicks = 0;

            if (releaseLight)
                releaseLight.Destroy();

            releaseLight = null;

            if (gazeLamp)
                gazeLamp.Destroy();

            gazeLamp = null;
            return;
        }

        int idx = PoseNumber(CurState);
        int nxt = PoseNumber(CurState.NextState);
        int durationT = max(1,CurState.Tics);

        Vector3 p0,p1;
        Vector2 a0,a1;

        [p0,a0] = ChestPose(idx);
        [p1,a1] = ChestPose(nxt);

        double u = clamp(
            1.0-(1.0*tics)/durationT,
            0.0,
            1.0
        );

        Vector3 offsetEye = p0+(p1-p0)*u;
        Vector2 facingEye = a0+(a1-a0)*u;

        double ca = cos(angle);
        double sa = sin(angle);

        Vector3 lampPos = Vec3Offset(
            offsetEye.x*ca-offsetEye.y*sa,
            offsetEye.x*sa+offsetEye.y*ca,
            offsetEye.z
        );

        if (!gazeLamp)
        {
            gazeLamp = Actor.Spawn("SinewGaze",lampPos);

            if (!gazeLamp)
                return;

            gazeLamp.master = self;
        }

        gazeLamp.SetOrigin(lampPos,true);
        gazeLamp.angle = angle+facingEye.x;
        gazeLamp.pitch = facingEye.y;

        // Follow the existing 17-tic wind-up.
        // An interrupted throw never flashes.
        double flareAmount = 0;

        if (
            heldVoid
            && idx >= 20
            && idx <= 23
            && InStateSequence(
                CurState,
                FindState("Missile")
            )
        )
        {
            double progressEye = clamp(
                (idx+u-20.0)*0.25,
                0.0,
                1.0
            );

            flareAmount =
                0.76*progressEye*progressEye;
        }

        if (flashTicks > 0)
        {
            // Keep the burst just in front of the
            // sternum as the torso twists.
            double azEye = gazeLamp.angle;
            double elEye = gazeLamp.pitch;

            Vector3 hotSpotPos = lampPos+(
                5.0*cos(azEye)*cos(elEye),
                5.0*sin(azEye)*cos(elEye),
                -5.0*sin(elEye)
            );

            if (flashTicks == 12)
            {
                releaseLight = Actor.Spawn(
                    "SinewCitronFlash",
                    hotSpotPos
                );
            }

            if (releaseLight)
                releaseLight.SetOrigin(hotSpotPos,true);

            double tailEye = min(1.0,flashTicks/10.0);

            flareAmount =
                tailEye*tailEye*(3.0-2.0*tailEye);

            flashTicks--;
        }

        // Suppress violet spill during peak to
        // retain yellow-green contrast.
        double violetMix = flareAmount;

        if (flashTicks >= 8)
            violetMix *= 0.10;
        else if (flashTicks >= 5)
            violetMix *= 0.55;

        gazeLamp.args[0] = 51+int(153*violetMix);
        gazeLamp.args[1] = 7+int(77*violetMix);
        gazeLamp.args[2] = 103+int(152*violetMix);
        gazeLamp.args[3] = 68+int(97*violetMix);

        if (flareAmount <= 0.01)
        {
            if (irisLeft || irisRight)
                ClearIris();

            return;
        }

        Vector3 spanA = EyeHalfSpan(idx);
        Vector3 spanB = EyeHalfSpan(nxt);

        Vector3 spanLocal = spanA+(spanB-spanA)*u;

        Vector3 halfWorld = (
            spanLocal.x*ca-spanLocal.y*sa,
            spanLocal.x*sa+spanLocal.y*ca,
            spanLocal.z
        );

        double yawEye = angle+facingEye.x;

        Vector3 surfaceEye = lampPos+(
            0.84*cos(yawEye)*cos(facingEye.y),
            0.84*sin(yawEye)*cos(facingEye.y),
            -0.84*sin(facingEye.y)
        );

        irisLeft = PlaceIris(
            irisLeft,
            surfaceEye+halfWorld,
            flareAmount
        );

        irisRight = PlaceIris(
            irisRight,
            surfaceEye-halfWorld,
            flareAmount
        );
    }

    void ClearVoid()
    {
        if (heldVoid)
        {
            heldVoid.A_StopSound(CHAN_BODY);
            heldVoid.Destroy();
            heldVoid = null;
        }
    }

    override void Tick()
    {
        Super.Tick();
        TrackGaze();

        if (!heldVoid)
            return;

        if (
            health <= 0
            || !InStateSequence(
                CurState,
                FindState("Missile")
            )
            || frame > 3
        )
        {
            ClearVoid();
            return;
        }

        Vector3 clawA,clawB;
        double blendT,ageT;

        if (frame == 0)
        {
            clawA = (11,13,24);
            clawB = (-4,33,62);
            blendT = 1-tics/4.0;
            ageT = 4-tics;
        }
        else if (frame == 1)
        {
            clawA = (-4,33,62);
            clawB = (-9,27,64);
            blendT = 1-tics/5.0;
            ageT = 9-tics;
        }
        else if (frame == 2)
        {
            clawA = (-9,27,64);
            clawB = (17,31,57);
            blendT = 1-tics/6.0;
            ageT = 15-tics;
        }
        else
        {
            clawA = (17,31,57);
            clawB = (40,-7,40);
            blendT = 1-tics/2.0;
            ageT = 17-tics;
        }

        Vector3 tipPos = clawA+(clawB-clawA)*blendT;

        double ca = cos(angle);
        double sa = sin(angle);

        heldVoid.SetOrigin(
            Vec3Offset(
                tipPos.x*ca-tipPos.y*sa,
                tipPos.x*sa+tipPos.y*ca,
                tipPos.z
            ),
            true
        );

        double growT = clamp(ageT/13.0,0.0,1.0);

        double orbSize =
            0.001+0.174*growT*growT*(3-2*growT);

        heldVoid.scale = (orbSize,orbSize);
        heldVoid.alpha = min(1.0,ageT/5.0);
    }

    States
    {
    Missile:
        S3DA A 4
        {
            A_FaceTarget();
            ClearVoid();

            heldVoid = Actor.Spawn(
                "SinewGather",
                Vec3Offset(0,0,24)
            );

            if (heldVoid)
            {
                heldVoid.master = self;

                heldVoid.A_StartSound(
                    "sinew/vxrise",
                    CHAN_BODY,
                    0,
                    0.72
                );
            }
        }

        S3DA B 5 A_FaceTarget;
        S3DA C 6 A_FaceTarget;

        S3DA D 2 A_StartSound(
            "sinew/swing",
            CHAN_BODY,
            0,
            0.65
        );

        S3DA E 2
        {
            ClearVoid();

            if (target && target.health > 0)
            {
                double ca = cos(angle);
                double sa = sin(angle);

                let bolt = SinewVoidBall(
                    Actor.Spawn(
                        "SinewVoidBall",
                        Vec3Offset(0,0,40)
                    )
                );

                if (bolt)
                {
                    A_StartSound(
                        "sinew/vxcast",
                        CHAN_WEAPON
                    );

                    flashTicks = 12;

                    bolt.Launch(
                        self,
                        target,
                        (40*ca+7*sa,40*sa-7*ca)
                    );
                }
            }
        }

        S3DA F 5;
        S3DA G 6;
        S3DA H 4;
        TNT1 A 0 A_Jump(256,"See");
        Stop;
    }
}
