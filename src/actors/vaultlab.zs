// TESTMAP laboratory. No AI, kill credit, combat effects or damage states.
class TAAVaultFigure : Actor
{
    Default
    {
        Radius 20;
        Height 60;
        +SOLID
        +USESPECIAL
        +NOBLOOD
    }

    bool posed;

    override bool Used(Actor user)
    {
        posed = !posed;
        if (posed) SetStateLabel("HeldPose");
        else SetStateLabel("Spawn");
        return true;
    }

    Name ShadowKind()
    {
        if (GetClassName() == 'LabSwarmer') return 'TAASwarmer';
        if (GetClassName() == 'LabRioter') return 'TAARioter';
        if (GetClassName() == 'LabSorcerer') return 'TAASorcerer';
        if (GetClassName() == 'LabPrism') return 'TAAPrism';
        if (GetClassName() == 'LabRammer') return 'TAARammer';
        if (GetClassName() == 'LabBrooder') return 'TAABrooder';
        return 'None';
    }
}

class LabSwarmer : TAAVaultFigure
{
    Default { XScale 1.07; YScale 1.11; }
    States
    {
    Spawn:
        S3DI A -1;
        Stop;
    HeldPose:
        S3DA F -1;
        Stop;
    }
}

class LabRioter : TAAVaultFigure
{
    States
    {
    Spawn:
        CQID A -1;
        Stop;
    HeldPose:
        CQVO J -1;
        Stop;
    }
}

class LabSorcerer : TAAVaultFigure
{
    States
    {
    Spawn:
        VJID A -1;
        Stop;
    HeldPose:
        VJBM F -1;
        Stop;
    }
}

class LabPrism : TAAVaultFigure
{
    States
    {
    Spawn:
        PRID A -1;
        Stop;
    HeldPose:
        PRCS D -1;
        Stop;
    }
}

class LabRammer : TAAVaultFigure
{
    States
    {
    Spawn:
        S3DI A -1;
        Stop;
    HeldPose:
        RAML D -1;
        Stop;
    }
}

// Map arguments 0..3 retain PointLight RGB and intensity. Argument 4
// selects a path relative to the placed origin. One cycle is repeatable.
class TAAVaultLamp : PointLight
{
    Vector3 anchorPos;

    override void BeginPlay()
    {
        Super.BeginPlay();
        anchorPos = pos;
    }

    override void Tick()
    {
        Super.Tick();
        double t = (level.time % 350)*(360.0/350.0);
        Vector3 delta;
        if (args[4] == 0)
            delta = (156*cos(t),156*sin(t),0);
        else if (args[4] == 1)
            delta = (232*sin(t*2),0,0);
        else if (args[4] == 2)
            delta = (290*cos(t),145*sin(t),28*sin(t*2));
        else if (args[4] == 3)
            delta = (-290*cos(t),-145*sin(t),-28*sin(t*2));
        else if (args[4] == 5)
            delta = (108*sin(t),54*cos(t),40*sin(2*t));
        else if (args[4] == 6)
            delta = (85*cos(t),85*sin(t),28*sin(2*t));
        else
        {
            // Single-light atlas comparison bays: low/wide to high/near overhead.
            double radiusNow = 95+70*cos(t*2);
            delta = (radiusNow*cos(t),radiusNow*sin(t),-65*cos(t*2));
        }
        SetOrigin(anchorPos+delta,true);
    }
}

class LabBrooder : TAAVaultFigure
{
    Default
    {
        Radius 31;
        Height 56;
        +NOGRAVITY
    }
    States
    {
    Spawn:
        PAIN A -1;
        Stop;
    HeldPose:
        PAIN C -1;
        Stop;
    }
}
