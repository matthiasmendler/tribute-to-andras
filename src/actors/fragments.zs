// Flight loops until actual contact, even in a tall shaft. The mesh origin
// is the low point of every pose, including the two settling frames.
class TAAFragment : Actor
{
    Default
    {
        Radius 4;
        Height 6;
        +NOBLOCKMAP
        +DROPOFF
        +THRUACTORS
        +NOTELEPORT
        +NOBLOOD
    }
    bool bounced, settled;
    int lifeTicks;

    override void Tick()
    {
        Super.Tick();
        if (settled) return;
        if (++lifeTicks > 350) { Destroy(); return; }
        if (vel.z > 0 || pos.z > floorz + 0.1) return;
        if (!bounced && ceilingz-floorz > height+6)
        {
            bounced = true;
            vel.xy = vel.xy * 0.42;
            vel.z = 2.4;
            return;
        }
        settled = true;
        vel = (0,0,0);
        SetStateLabel("Land");
    }

    static void Scatter(Actor body, class<Actor> chunkType, double dz, double yawOffset)
    {
        let piece = Actor.Spawn(chunkType,body.Vec3Offset(0,0,dz));
        if (!piece) return;
        double az = body.angle + yawOffset + frandom[TAAGibs](-18,18);
        double speedXY = frandom[TAAGibs](2.4,5.6);
        piece.angle = az;
        piece.vel = (cos(az)*speedXY,sin(az)*speedXY,frandom[TAAGibs](3.0,6.8));
    }
}

class VJCrown : TAAFragment
{
    States
    {
    Spawn:
        VJGH ABCDEFGH 2;
        Loop;
    Land:
        VJGH J 2;
        VJGH K 3;
        VJGH I 315;
    Fade:
        VJGH I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibBeak : TAAFragment
{
    States
    {
    Spawn:
        GQRA ABCDEFGH 2;
        Loop;
    Land:
        GQRA J 2;
        GQRA K 3;
        GQRA I 315;
    Fade:
        GQRA I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibArm : TAAFragment
{
    States
    {
    Spawn:
        GQRB ABCDEFGH 2;
        Loop;
    Land:
        GQRB J 2;
        GQRB K 3;
        GQRB I 315;
    Fade:
        GQRB I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibRibs : TAAFragment
{
    States
    {
    Spawn:
        GQRC ABCDEFGH 2;
        Loop;
    Land:
        GQRC J 2;
        GQRC K 3;
        GQRC I 315;
    Fade:
        GQRC I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibFoot : TAAFragment
{
    States
    {
    Spawn:
        GQRD ABCDEFGH 2;
        Loop;
    Land:
        GQRD J 2;
        GQRD K 3;
        GQRD I 315;
    Fade:
        GQRD I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibHand : TAAFragment
{
    States
    {
    Spawn:
        GQRE ABCDEFGH 2;
        Loop;
    Land:
        GQRE J 2;
        GQRE K 3;
        GQRE I 315;
    Fade:
        GQRE I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibDome : TAAFragment
{
    States
    {
    Spawn:
        GQPA ABCDEFGH 2;
        Loop;
    Land:
        GQPA J 2;
        GQPA K 3;
        GQPA I 315;
    Fade:
        GQPA I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibFist : TAAFragment
{
    States
    {
    Spawn:
        GQPB ABCDEFGH 2;
        Loop;
    Land:
        GQPB J 2;
        GQPB K 3;
        GQPB I 315;
    Fade:
        GQPB I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibHoof : TAAFragment
{
    States
    {
    Spawn:
        GQPC ABCDEFGH 2;
        Loop;
    Land:
        GQPC J 2;
        GQPC K 3;
        GQPC I 315;
    Fade:
        GQPC I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibPec : TAAFragment
{
    States
    {
    Spawn:
        GQPD ABCDEFGH 2;
        Loop;
    Land:
        GQPD J 2;
        GQPD K 3;
        GQPD I 315;
    Fade:
        GQPD I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibTail : TAAFragment
{
    States
    {
    Spawn:
        GQPE ABCDEFGH 2;
        Loop;
    Land:
        GQPE J 2;
        GQPE K 3;
        GQPE I 315;
    Fade:
        GQPE I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibHorn : TAAFragment
{
    States
    {
    Spawn:
        GQMA ABCDEFGH 2;
        Loop;
    Land:
        GQMA J 2;
        GQMA K 3;
        GQMA I 315;
    Fade:
        GQMA I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibKnee : TAAFragment
{
    States
    {
    Spawn:
        GQMB ABCDEFGH 2;
        Loop;
    Land:
        GQMB J 2;
        GQMB K 3;
        GQMB I 315;
    Fade:
        GQMB I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibPlate : TAAFragment
{
    States
    {
    Spawn:
        GQMC ABCDEFGH 2;
        Loop;
    Land:
        GQMC J 2;
        GQMC K 3;
        GQMC I 315;
    Fade:
        GQMC I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibBoot : TAAFragment
{
    States
    {
    Spawn:
        GQMD ABCDEFGH 2;
        Loop;
    Land:
        GQMD J 2;
        GQMD K 3;
        GQMD I 315;
    Fade:
        GQMD I 2 A_FadeOut(0.1);
        Loop;
    }
}

class TAAGibGauntlet : TAAFragment
{
    States
    {
    Spawn:
        GQME ABCDEFGH 2;
        Loop;
    Land:
        GQME J 2;
        GQME K 3;
        GQME I 315;
    Fade:
        GQME I 2 A_FadeOut(0.1);
        Loop;
    }
}
