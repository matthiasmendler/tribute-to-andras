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
    int previousQuality;
    bool atlasPeerOnly;
    TAAGroundShade atlasPeerOwner;
    Actor atlasLamp;
    TAASoftShade blob;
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

    virtual void ResetAtlas(bool releasePeer) {}
    virtual bool RenderAtlas(double width, double strength, Vector3 placement, bool smoothMove)
    {
        return false;
    }

    void SleepShade()
    {
        alpha = 0;
        bInvisible = true;
        ResetAtlas(true);
        if (blob) blob.Destroy();
        blob = null;
        started = false;
        detailed = false;
        atlasLamp = null;
        drift = (0,0);
        goalDrift = (0,0);
    }

    override void Tick()
    {
        Super.Tick();
        if (!master) return;
        // The second atlas sprite shares the generated state table but
        // has no light sampling, distance checks, or shadow-controller AI.
        if (atlasPeerOnly)
        {
            if (!atlasPeerOwner) Destroy();
            return;
        }
        int quality = clamp(taa_shadows,0,3);
        bool changed = previousQuality != quality;
        previousQuality = quality;
        if (!quality || (!bodyShade && quality==1))
        {
            if (started) SleepShade();
            return;
        }
        // Full skips both the nearest-player query and distance culling.
        if (!started && !changed && quality!=3 && (level.time+phase)%4 != 0) return;
        double rangeNow = quality==3 ? 0. : PlayerRange();
        if (rangeNow >= FadeEnd || (!bodyShade && rangeNow >= BlendEnd) ||
            master.bInvisible || master.sprite == GetSpriteIndex('TNT1'))
        {
            if (started) SleepShade();
            return;
        }
        double detail = quality==1 ? 0. : clamp((BlendEnd-rangeNow)/(BlendEnd-FullEnd),0.0,1.0);
        double fade = clamp((FadeEnd-rangeNow)/(FadeEnd-FadeStart),0.0,1.0);
        bool needDetail = detail > 0;
        bool needBlob = bodyShade && detail < 1;
        if (!needBlob && blob && (changed || rangeNow < FullEnd-64))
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
        if (!bodyShade && (!detailed || previousPose != master.sprite))
        {
            previousPose = master.sprite;
            if (!SelectMask(master.GetClassName(),0))
            {
                SleepShade();
                return;
            }
        }

        Vector3 here = (master.pos.x,master.pos.y,master.floorz+0.35);
        if (!started || abs(here.z-sampledAt.z)>2 ||
            (here.xy-sampledAt.xy).Length()>(needDetail ? 6.0 : 24.0))
            SampleGround(here);

        double slope = sqrt(gradientX*gradientX + gradientY*gradientY);
        angle = slope > 0.001 ? atan2(gradientY,gradientX) : master.angle;
        pitch = -atan2(slope,1.0);
        roll = master.angle-angle;
        double width = master.scale.x*coverage;
        if (bodyShade && needDetail)
        {
            if (!detailed || changed || (level.time+phase)%3 == 0)
            {
                let tracker = TAAShadowHandler(EventHandler.Find("TAAShadowHandler"));
                if (tracker)
                {
                    goalDrift = tracker.Projection(master,self);
                }
            }
            if (!detailed || changed) drift = goalDrift;
            else drift += (goalDrift-drift)*0.38;
        }
        if (!needDetail) atlasLamp = null;

        double gap = max(0.0,master.pos.z-master.floorz);
        double fadeHeight = BrooderShade(self) ? 384.0 : 110.0;
        double density = master.alpha*coverage*clamp(1.0-gap/fadeHeight,0.0,1.0)*fade;
        bool smoothMove = started && abs(pos.z-here.z)<8 && (here.xy-pos.xy).Length()<48;

        Vector3 placement = here;
        if (bodyShade && needDetail)
        {
            // Bounded airborne cast offset shared by both reusable sprites.
            Vector2 castOffset = drift*min(gap,48.0)*coverage*coverage;
            placement += (castOffset.x,castOffset.y,
                          gradientX*castOffset.x+gradientY*castOffset.y);
        }
        bInvisible = !needDetail;
        alpha = density*detail;
        if (needDetail)
        {
            if (bodyShade)
            {
                if (!RenderAtlas(width,density*detail,placement,smoothMove))
                {
                    SleepShade();
                    return;
                }
            }
            else
            {
                frame = master.frame;
                scale = (width,width);
            }
        }
        else if (detailed || changed || rangeNow > BlendEnd+64)
        {
            ResetAtlas(quality==1 || rangeNow > BlendEnd+64);
        }
        if (needBlob && blob)
        {
            // Keep the oval anchored to the floor, independent of light and facing.
            double extent = width*clamp(master.radius/20.0,0.95,1.42);
            blob.scale = (extent,extent);
            blob.angle = slope > 0.001 ? angle : 0;
            blob.pitch = pitch;
            blob.roll = 0;
            blob.alpha = density*(1.0-detail);
            blob.SetOrigin(here+(0,0,0.07),smoothMove && !freshBlob);
        }
        else if (blob) blob.alpha = 0;
        SetOrigin(placement,smoothMove);
        started = true;
        detailed = needDetail;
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
        if (kind != 'TAABrooder' && !TAAShadowFrames.Supports(kind)) return;
        class<Actor> shadeClass = "TAAGroundShade";
        if (kind == 'TAABrooder') shadeClass = "BrooderShade";
        else if (kind == 'TAARammer') shadeClass = "TAARammerAtlasShade";
        else if (kind == 'TAAPrism') shadeClass = "TAAPrismAtlasShade";
        else if (kind == 'TAASwarmer') shadeClass = "TAASwarmerAtlasShade";
        else if (kind == 'TAARioter') shadeClass = "TAARioterAtlasShade";
        else if (kind == 'TAASorcerer') shadeClass = "TAASorcererAtlasShade";
        let shade = TAAGroundShade(Actor.Spawn(shadeClass,body.pos));
        if (!shade) return;
        shade.master = body;
        shade.phase = serial++ % 36;
        shade.bodyShade = kind == 'TAABrooder' || kind == 'TAASwarmer' || kind == 'TAARioter' ||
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

    Vector2 Projection(Actor body, TAAGroundShade atlasCaster)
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

        // The atlas uses one visible lamp. Keep the previous lamp while it
        // is within 82% of the strongest candidate to avoid rapid flips.
        if (second && atlasCaster.atlasLamp == second && runner >= best*0.82)
        {
            Actor swap = first;
            first = second;
            second = swap;
            double powerSwap = best;
            best = runner;
            runner = powerSwap;
        }

        // Try the runner-up only if the strongest lamp is blocked.
        for (int j=0; j<2; j++)
        {
            Actor source = j==0 ? first : second;
            if (!source) continue;
            Vector3 ray = source.pos-hub;
            double span = ray.xy.Length();
            if (body.LineTrace(span < 1 ? 0 : atan2(ray.y,ray.x),max(0.1,ray.Length()-1),
                -atan2(ray.z,span),TRF_ABSPOSITION|TRF_THRUACTORS,hub.z,hub.x,hub.y)) continue;
            double weight = j==0 ? best : runner;
            atlasCaster.atlasLamp = source;
            if (span < 1) return (0,0);
            double ratio = min(0.90,span/max(42.0,ray.z));
            return ray.xy*(-ratio*min(1.0,weight*3.0)/span);
        }
        atlasCaster.atlasLamp = null;
        return (0,0);
    }
}

// A single overhead silhouette follows the common ground and light projection.
class BrooderShade : TAAGroundShade
{
    override bool RenderAtlas(double width, double strength, Vector3 placement, bool smoothMove)
    {
        scale = (0.5*width,0.5*width);
        alpha = strength*0.55;
        return true;
    }
    States
    {
    Spawn:
        BDSH A -1;
        Stop;
    }
}
