// One translucent floor sprite per body, independent of the model's render style.
class TAAGroundShade : TAAShadowFrames
{
    Default
    {
        Radius 1;
        Height 1;
        +FLATSPRITE
        +NOINTERACTION
        +NOBLOCKMAP
        +NOGRAVITY
        +NOTELEPORT
        RenderStyle "Translucent";
        Alpha 0;
    }

    SpriteID previousPose;
    bool started, mapped;
    Vector3 sampledAt;
    double gradientX, gradientY, coverage;

    // Sample around the supporting surface, including solid 3D floors.
    double GroundOffset(double dx, double dy)
    {
        FLineTraceData probe;
        if (master.LineTrace(0, 40, 90, TRF_ABSPOSITION|TRF_THRUACTORS,
            master.floorz+20, master.pos.x+dx, master.pos.y+dy, probe))
            return 20-probe.Distance;
        return -20;
    }

    void SampleGround(Vector3 here)
    {
        sampledAt = here;
        double reach = clamp(master.radius, 5.0, 19.0);
        double east = GroundOffset(reach, 0);
        double west = GroundOffset(-reach, 0);
        double north = GroundOffset(0, reach);
        double south = GroundOffset(0, -reach);
        // Opposite points on a continuous plane cancel. Pull the shadow
        // inward at a drop instead of tilting it across a stair or void.
        if (abs(east+west)>1 || abs(north+south)>1)
        {
            coverage = 0.62;
            gradientX = gradientY = 0;
            return;
        }
        coverage = 1;
        gradientX = (east-west)/(2*reach);
        gradientY = (north-south)/(2*reach);
    }

    override void Tick()
    {
        Super.Tick();
        if (!master)
        {
            Destroy();
            return;
        }

        if (!started || previousPose != master.sprite)
        {
            previousPose = master.sprite;
            mapped = SelectMask(master.GetClassName());
        }
        if (!mapped || master.bInvisible)
        {
            alpha = 0;
            started = false;
            return;
        }

        frame = master.frame;
        Vector3 here = (master.pos.x, master.pos.y, master.floorz+0.35);
        if (!started || abs(here.z-sampledAt.z)>2 || (here.xy-sampledAt.xy).Length()>6)
            SampleGround(here);

        double slope = sqrt(gradientX*gradientX + gradientY*gradientY);
        angle = slope > 0.001 ? atan2(gradientY,gradientX) : master.angle;
        pitch = -atan2(slope,1.0);
        roll = master.angle-angle;
        double width = master.scale.x*coverage;
        scale = (width,width);
        double gap = max(0.0,master.pos.z-master.floorz);
        alpha = master.alpha*coverage*clamp(1.0-gap/110.0,0.0,1.0);

        bool smoothMove = started && abs(pos.z-here.z)<8 && (here.xy-pos.xy).Length()<48;
        SetOrigin(here,smoothMove);
        started = true;
    }
}

class TAAShadowHandler : EventHandler
{
    override void WorldThingSpawned(WorldEvent e)
    {
        Actor body = e.Thing;
        if (!body || !TAAShadowFrames.Supports(body.GetClassName())) return;
        let shade = TAAGroundShade(Actor.Spawn("TAAGroundShade",body.pos));
        if (shade) shade.master = body;
    }
}
