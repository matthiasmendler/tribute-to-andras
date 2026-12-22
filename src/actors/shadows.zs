class TAAShadowBand : TAAShadowFrames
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

    override void Tick()
    {
        Super.Tick();
        if (!master) Destroy();
    }
}

class TAASoftShade : TAAShadowBand
{
    States
    {
    Spawn:
        TBLB A -1;
        Stop;
    }
}

class TAAGroundShade : TAAShadowBand
{
    const FullEnd = 512.0;
    const BlendEnd = 640.0;
    const FadeStart = 1152.0;
    const FadeEnd = 1408.0;
    bool bodyShade, detailed;
    TAASoftShade blob;
    TAAShadowBand middle, upper;
    Vector2 goalDrift, drift;
    int phase;
    SpriteID previousPose;
    bool started;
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

    void PlaceBand(TAAShadowBand piece, double lift, Vector3 here, bool interpolate)
    {
        if (!piece) return;
        piece.frame = frame;
        piece.angle = angle;
        piece.pitch = pitch;
        piece.roll = roll;
        piece.scale = scale;
        piece.alpha = alpha;
        Vector2 offsetXY = drift*(lift*coverage*coverage*master.scale.x);
        double dz = gradientX*offsetXY.x+gradientY*offsetXY.y;
        piece.SetOrigin(here+(offsetXY.x,offsetXY.y,dz+lift*0.001),interpolate);
    }

    // Use the nearest player pawn so co-op peers make identical spawn choices.
    double PlayerRange()
    {
        double nearest = FadeEnd;
        for (int i=0; i<MAXPLAYERS; i++)
        {
            if (!playeringame[i] || !players[i].mo) continue;
            nearest = min(nearest,master.Vec3To(players[i].mo).Length());
        }
        return nearest;
    }

    void DropBands()
    {
        if (middle) middle.Destroy();
        if (upper) upper.Destroy();
        middle = null;
        upper = null;
    }

    void SleepShade()
    {
        alpha = 0;
        bInvisible = true;
        DropBands();
        if (blob) blob.Destroy();
        blob = null;
        started = false;
        detailed = false;
        drift = (0,0);
        goalDrift = (0,0);
    }

    override void Tick()
    {
        Super.Tick();
        if (!master) return;
        // Sleeping controllers check distance every four tics. They do no
        // lighting, ground traces, pose selection or sprite movement.
        if (!started && (level.time+phase)%4 != 0) return;
        double rangeNow = PlayerRange();
        if (rangeNow >= FadeEnd || (!bodyShade && rangeNow >= BlendEnd) ||
            master.bInvisible || master.sprite == GetSpriteIndex('TNT1'))
        {
            if (started) SleepShade();
            return;
        }

        double detail = clamp((BlendEnd-rangeNow)/(BlendEnd-FullEnd),0.0,1.0);
        double fade = clamp((FadeEnd-rangeNow)/(FadeEnd-FadeStart),0.0,1.0);
        bool needBands = detail > 0;
        bool needBlob = bodyShade && detail < 1;
        if (bodyShade && needBands && !middle)
        {
            middle = TAAShadowBand(Actor.Spawn("TAAShadowBand",master.pos));
            upper = TAAShadowBand(Actor.Spawn("TAAShadowBand",master.pos));
            if (middle) middle.master = master;
            if (upper) upper.master = master;
        }
        // Keep hidden helpers over a short buffer to avoid spawn churn.
        if (rangeNow > BlendEnd+64 && middle) DropBands();
        if (rangeNow < FullEnd-64 && blob)
        {
            blob.Destroy();
            blob = null;
        }
        bool freshBlob = needBlob && !blob;
        if (freshBlob)
        {
            blob = TAASoftShade(Actor.Spawn("TAASoftShade",master.pos));
            if (blob) blob.master = master;
        }
        if (needBands && (!detailed || previousPose != master.sprite))
        {
            previousPose = master.sprite;
            Name kind = master.GetClassName();
            if (TAAVaultFigure(master)) kind = TAAVaultFigure(master).ShadowKind();
            if (!SelectMask(kind,0))
            {
                SleepShade();
                return;
            }
            if (middle) middle.SelectMask(kind,1);
            if (upper) upper.SelectMask(kind,2);
        }

        Vector3 here = (master.pos.x,master.pos.y,master.floorz+0.35);
        if (!started || abs(here.z-sampledAt.z)>2 ||
            (here.xy-sampledAt.xy).Length()>(needBands ? 6.0 : 24.0))
            SampleGround(here);

        double slope = sqrt(gradientX*gradientX + gradientY*gradientY);
        angle = slope > 0.001 ? atan2(gradientY,gradientX) : master.angle;
        pitch = -atan2(slope,1.0);
        roll = master.angle-angle;
        double width = master.scale.x*coverage;
        if (bodyShade)
        {
            int period = needBands ? 3 : 9;
            if (!started || (level.time+phase)%period == 0)
            {
                let tracker = TAAShadowHandler(EventHandler.Find("TAAShadowHandler"));
                if (tracker) goalDrift = tracker.Projection(master,needBands);
            }
            if (!started) drift = goalDrift;
            else drift += (goalDrift-drift)*(needBands ? 0.38 : 0.19);
        }
        double gap = max(0.0,master.pos.z-master.floorz);
        double density = master.alpha*coverage*clamp(1.0-gap/110.0,0.0,1.0)*fade;
        bool smoothMove = started && abs(pos.z-here.z)<8 && (here.xy-pos.xy).Length()<48;

        bInvisible = !needBands;
        alpha = density*detail;
        if (needBands)
        {
            frame = master.frame;
            double sizeNow = bodyShade ? width/0.875 : width;
            scale = (sizeNow,sizeNow);
            PlaceBand(middle,26,here,smoothMove && detailed);
            PlaceBand(upper,50,here,smoothMove && detailed);
        }
        else if (detailed)
        {
            if (middle) middle.alpha = 0;
            if (upper) upper.alpha = 0;
        }
        if (needBlob && blob)
        {
            Vector2 shiftXY = drift*(14*width*coverage);
            double dz = gradientX*shiftXY.x+gradientY*shiftXY.y;
            double extent = width*clamp(master.radius/20.0,0.95,1.42);
            blob.scale = (extent,extent);
            blob.angle = angle;
            blob.pitch = pitch;
            blob.roll = roll;
            blob.alpha = density*(1.0-detail);
            blob.SetOrigin(here+(shiftXY.x,shiftXY.y,dz+0.07),smoothMove && !freshBlob);
        }
        else if (blob) blob.alpha = 0;
        SetOrigin(here,smoothMove);
        started = true;
        detailed = needBands;
    }
}

// Track map lights and known GLDEFS emitters once per level, including
// NOBLOCKMAP actors. No renderer settings or client-side state enter play.
class TAAShadowHandler : EventHandler
{
    Array<Actor> bulbs;
    int serial;

    override void WorldThingSpawned(WorldEvent e)
    {
        Actor body = e.Thing;
        if (!body) return;
        Name kind = body.GetClassName();
        if (PointLight(body) || SinewVoidBall(body) || SinewCollapse(body) ||
            PrismCore(body) || CantorFlare(body) || VJFocus(body) ||
            SinewCitronFlash(body) || RammerField(body))
        {
            bulbs.Push(body);
            return;
        }
        if (TAAVaultFigure(body)) kind = TAAVaultFigure(body).ShadowKind();
        if (!TAAShadowFrames.Supports(kind)) return;
        let shade = TAAGroundShade(Actor.Spawn("TAAGroundShade",body.pos));
        if (!shade) return;
        shade.master = body;
        shade.phase = serial++ % 36;
        shade.bodyShade = kind == 'TAASwarmer' || kind == 'TAARioter' ||
            kind == 'TAASorcerer' || kind == 'TAAPrism' || kind == 'TAARammer';
    }

    override void WorldTick()
    {
        for (int i = int(bulbs.Size())-1; i >= 0; i--)
            if (!bulbs[i]) bulbs.Delete(i);
    }

    // Approximate GLDEFS radii in world units. Track the moving emitters
    // directly so a passing orb can outweigh a much more distant lamp.
    double Reach(Actor bulb)
    {
        if (PointLight(bulb)) return bulb.args[3]*2.0;
        if (PrismCore(bulb)) return 690.0*PrismCore(bulb).radiance;
        if (SinewCollapse(bulb)) return 450;
        if (SinewCitronFlash(bulb)) return max(0,540-66*bulb.frame);
        if (CantorCrest(bulb)) return 426;
        if (CantorBell(bulb)) return 254;
        if (CantorFlare(bulb)) return 166;
        if (VJStrike(bulb)) return 272;
        if (VJFocus(bulb)) return 190;
        return 172;
    }

    Vector2 Projection(Actor body, bool fullDetail)
    {
        Vector3 hub = body.pos + (0,0,24);
        Actor first = null, second = null;
        double best = 0, runner = 0;
        for (int i=0; i<bulbs.Size(); i++)
        {
            Actor bulb = bulbs[i];
            if (!bulb || bulb.bDormant || bulb.master == body) continue;
            Vector3 rel = hub-bulb.pos;
            if (abs(rel.x)>768 || abs(rel.y)>768) continue;
            double radiusNow = Reach(bulb);
            if (radiusNow<=0) continue;
            double dist = rel.Length();
            if (dist>=radiusNow) continue;
            double power = 1.0-dist/radiusNow;
            if (PointLight(bulb))
                power *= max(bulb.args[0],max(bulb.args[1],bulb.args[2]))/255.0;
            else power *= 1.6;
            if (power>best)
            {
                second=first;
                runner=best;
                first=bulb;
                best=power;
            }
            else if (power>runner)
            {
                second=bulb;
                runner=power;
            }
        }

        // Bound occlusion work to two rays per update. A signed vector blend
        // shortens the cast between opposing lamps, avoiding angle flips.
        Vector2 drift = (0,0);
        double total = 0;
        for (int j=0; j<(fullDetail ? 2 : 1); j++)
        {
            Actor source = j==0 ? first : second;
            if (!source) continue;
            Vector3 ray = source.pos-hub;
            double span = ray.xy.Length();
            if (span<1) continue;
            if (body.LineTrace(atan2(ray.y,ray.x),max(0.1,ray.Length()-1),
                -atan2(ray.z,span),TRF_ABSPOSITION|TRF_THRUACTORS,hub.z,hub.x,hub.y)) continue;
            double weight = j==0 ? best : runner;
            weight *= weight;
            double extension = min(0.64,span/max(55.0,ray.z+24));
            drift -= ray.xy*(weight*extension/span);
            total += weight;
        }
        return drift/max(0.045,total);
    }
}
