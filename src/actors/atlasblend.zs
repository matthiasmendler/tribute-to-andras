// The dense directional atlas uses two reusable actors, not one actor per mask.
// In a stable pose we blend the strongest two of four bilinear samples.
// When either sample changes, retire it at zero opacity before replacing it.
class TAARammerBlendShade : TAAGroundShade
{
    const BlendStep = 0.5; // a full crossfade takes two game tics

    TAARammerBlendShade atlasPeer;
    bool slotValid, blendReady;
    SpriteID slotPose;
    int slotFrame;
    double blendWeight;
    int lockedDestination;
    int wantedA, wantedB;
    double wantedWeightA, wantedWeightB;
    int lastAtlasMode;
    int shaderPoseID;
    bool shaderConfigured;
    TAARammerBlendShade wallA, wallB, capA, capB;
    Vector3 capOrigin;
    int capCode, faceCode;
    double faceScale;
    Vector3 wallOrigin;
    double wallFacing;
    int wallCode;
    Line receiver;
    Vector2 lastProbe, lastCast;
    int probeTime;

    virtual class<Actor> AtlasPeerClass() { return null; }

    virtual int ShaderPoseIndex() { return -1; }
    virtual bool SelectShaderPage(int page) { return false; }

    virtual int AtlasDirections() { return 16; }
    virtual int AtlasElevations() { return 5; }
    virtual double AtlasSlope(int tier) { return 0.; }

    override void OnDestroy()
    {
        ClearWall();
        if (atlasPeer) atlasPeer.Destroy();
        atlasPeer = null;
        Super.OnDestroy();
    }

    override void ResetAtlas(bool releasePeer)
    {
        ClearWall();
        slotValid = false;
        SetShaderStyle(false);
        blendReady = false;
        blendWeight = 0;
        lockedDestination = -1;
        if (atlasPeer)
        {
            atlasPeer.alpha = 0;
            atlasPeer.SetShaderStyle(false);
            atlasPeer.bInvisible = true;
            atlasPeer.slotValid = false;
            if (releasePeer)
            {
                atlasPeer.Destroy();
                atlasPeer = null;
            }
        }
    }

    int Variant(int tier, int heading)
    {
        return tier == 0 ? 0 : 1+(tier-1)*AtlasDirections()+heading;
    }

    // Only the two strongest of the four adjacent samples need draw calls.
    // The omitted weight is renormalized, not thrown away as darkening.
    void ConsiderMask(int variant, double contribution)
    {
        if (contribution <= 0.0001) return;
        if (contribution > wantedWeightA)
        {
            wantedB = wantedA;
            wantedWeightB = wantedWeightA;
            wantedA = variant;
            wantedWeightA = contribution;
        }
        else if (contribution > wantedWeightB)
        {
            wantedB = variant;
            wantedWeightB = contribution;
        }
    }

    void PickTargets(Vector2 cast)
    {
        wantedA = -1;
        wantedB = -1;
        wantedWeightA = 0;
        wantedWeightB = 0;
        int directions = AtlasDirections();
        int elevations = AtlasElevations();
        double reach = clamp(cast.Length(),0.,AtlasSlope(elevations));
        if (reach < 0.0001)
        {
            wantedA = 0;
            wantedWeightA = 1;
            return;
        }

        double heading = (atan2(cast.y,cast.x)-master.angle)*directions/360.;
        double sector = floor(heading);
        int h0 = (int(sector)%directions+directions)%directions;
        int h1 = (h0+1)%directions;
        double u = clamp(heading-sector,0.,1.);

        int low = 0;
        while (low+1 < elevations && reach > AtlasSlope(low+1)) low++;
        int high = low+1;
        double v = clamp((reach-AtlasSlope(low))/(AtlasSlope(high)-AtlasSlope(low)),0.,1.);

        // All azimuths share the same overhead tile; combine these weights.
        if (low == 0) ConsiderMask(0,1-v);
        else
        {
            ConsiderMask(Variant(low,h0),(1-u)*(1-v));
            ConsiderMask(Variant(low,h1),u*(1-v));
        }
        ConsiderMask(Variant(high,h0),(1-u)*v);
        ConsiderMask(Variant(high,h1),u*v);
        double total = wantedWeightA+wantedWeightB;
        wantedWeightA /= total;
        wantedWeightB /= total;
    }

    bool EnsurePeer()
    {
        if (atlasPeer) return true;
        atlasPeer = TAARammerBlendShade(Actor.Spawn(AtlasPeerClass(),pos));
        if (!atlasPeer) return false;
        atlasPeer.master = master;
        atlasPeer.atlasPeerOnly = true;
        atlasPeer.atlasPeerOwner = self;
        atlasPeer.bInvisible = true;
        return true;
    }

    bool LoadSlot(TAARammerBlendShade slot, int variant)
    {
        if (!slot || variant < 0) return false;
        if (!slot.SelectAtlas(variant)) return false;
        slot.atlasVariant = variant;
        slot.slotPose = master.sprite;
        slot.slotFrame = master.frame;
        slot.frame = master.frame;
        slot.slotValid = true;
        return true;
    }

    double WantedWeight(TAARammerBlendShade slot)
    {
        if (!slot || !slot.slotValid ||
            slot.slotPose != master.sprite || slot.slotFrame != master.frame) return 0.;
        if (slot.atlasVariant == wantedA) return wantedWeightA;
        if (slot.atlasVariant == wantedB) return wantedWeightB;
        return 0.;
    }

    double Approach(double current, double target)
    {
        if (abs(target-current) <= BlendStep) return target;
        return current+(target>current ? BlendStep : -BlendStep);
    }

    bool AdvanceBlend()
    {
        if (!blendReady)
        {
            if (!EnsurePeer() || !LoadSlot(self,wantedA)) return false;
            if (wantedB >= 0)
            {
                if (!LoadSlot(atlasPeer,wantedB)) return false;
            }
            else atlasPeer.slotValid = false;
            blendWeight = wantedWeightB;
            lockedDestination = -1;
            blendReady = true;
            return true;
        }
        // Finish a committed pose transition even if the MD3 advances again.
        // This is bounded to two tics; afterward we select the latest frame.
        // Never restart a fade every tic while a fast animation is playing.
        if (lockedDestination >= 0)
        {
            blendWeight = Approach(blendWeight,double(lockedDestination));
            if (blendWeight == double(lockedDestination)) lockedDestination = -1;
            return true;
        }

        double a = WantedWeight(self);
        double b = WantedWeight(atlasPeer);
        if (a > 0 && b > 0 && atlasVariant != atlasPeer.atlasVariant)
        {
            // Normal steady-state movement: continuously follow the actual
            // angular/elevation interpolation fraction, not a sector toggle.
            blendWeight = Approach(blendWeight,b/(a+b));
            return true;
        }

        if (a > 0)
        {
            // Slot A remains valid. Fade B to zero, then install the missing
            // neighbor only while its opacity is zero.
            blendWeight = Approach(blendWeight,0.);
            if (blendWeight == 0.)
            {
                int missing = atlasVariant == wantedA ? wantedB : wantedA;
                if (missing >= 0 && !LoadSlot(atlasPeer,missing)) return false;
            }
            return true;
        }
        if (b > 0)
        {
            blendWeight = Approach(blendWeight,1.);
            if (blendWeight == 1.)
            {
                int missing = atlasPeer.atlasVariant == wantedA ? wantedB : wantedA;
                if (missing >= 0 && !LoadSlot(self,missing)) return false;
            }
            return true;
        }

        // Neither old mask belongs to the new pose/elevation pair.
        // Retire the less visible actor in <= 1 tic, load the closest new
        // mask into it, then crossfade the old pose away in two tics.
        if (blendWeight <= .5)
        {
            blendWeight = Approach(blendWeight,0.);
            if (blendWeight == 0.)
            {
                if (!LoadSlot(atlasPeer,wantedA)) return false;
                lockedDestination = 1;
            }
        }
        else
        {
            blendWeight = Approach(blendWeight,1.);
            if (blendWeight == 1.)
            {
                if (!LoadSlot(self,wantedA)) return false;
                lockedDestination = 0;
            }
        }
        return true;
    }

    // Two translucent draws composite multiplicatively, not additively.
    // Compensate for the dip at mid-fade at a representative mask opacity.
    double MaskAlpha(double strength, double weight)
    {
        if (weight <= 0.) return 0.;
        if (weight >= 1.) return strength;
        return clamp((1.-(1.-0.65*strength)**weight)/0.65,0.,1.);
    }

    void PlaceSlot(TAARammerBlendShade slot, double width, double opacity,
                   Vector3 placement, bool smoothMove)
    {
        slot.alpha = slot.slotValid ? opacity : 0.;
        slot.bInvisible = slot.alpha <= 0.0001;
        double sizeNow = width*slot.AtlasScale(slot.atlasVariant);
        slot.scale = (sizeNow,sizeNow);
        if (slot != self)
        {
            slot.angle = angle;
            slot.pitch = pitch;
            slot.roll = roll;
            // Small depth separation avoids coplanar alpha-sorting artifacts.
            slot.SetOrigin(placement+(0,0,.025),smoothMove);
        }
    }

    // UZDoom 5.0.3 interpolates Alpha and angles at render FPS when opted in.
    // ChangeFlag keeps this experimental mode loadable on older GZDoom builds;
    // these builds lack INTERPOLATEALPHA and only get tic-based fades.
    void SetShaderStyle(bool enableShader)
    {
        if (shaderConfigured == enableShader) return;
        shaderConfigured = enableShader;
        bBright = enableShader;
        bInterpolateAngles = enableShader;
        A_ChangeFlag("INTERPOLATEALPHA",enableShader);
        A_SetRenderStyle(alpha,enableShader ? STYLE_TranslucentStencil : STYLE_Translucent);
        if (!enableShader) SetShade(0);
    }

    bool LoadShaderSlot(TAARammerBlendShade slot, int poseID)
    {
        if (!slot || poseID < 0 || !slot.SelectShaderPage(poseID/9)) return false;
        slot.shaderPoseID = poseID;
        slot.slotPose = master.sprite;
        slot.slotFrame = master.frame;
        slot.slotValid = true;
        slot.SetShaderStyle(true);
        return true;
    }

    bool AdvanceShaderPose(int poseID)
    {
        if (!blendReady)
        {
            if (!EnsurePeer() || !LoadShaderSlot(self,poseID)) return false;
            atlasPeer.slotValid = false;
            blendWeight = 0.;
            lockedDestination = -1;
            blendReady = true;
            return true;
        }
        // Unlike the two-strongest path, both slots can independently render
        // all four light samples. Reuse a slot only after it has spent a full
        // tic at zero opacity, so native interpolation never shows a new pose
        // with the alpha that belonged to the old one.
        if (lockedDestination >= 0)
        {
            blendWeight = Approach(blendWeight,double(lockedDestination));
            if (blendWeight == double(lockedDestination)) lockedDestination = -1;
            return true;
        }
        bool peerActive = blendWeight >= 1.;
        let active = peerActive ? atlasPeer : self;
        if (active.shaderPoseID == poseID) return true;
        let spare = peerActive ? self : atlasPeer;
        if (!LoadShaderSlot(spare,poseID)) return false;
        lockedDestination = peerActive ? 0 : 1;
        blendWeight = Approach(blendWeight,double(lockedDestination));
        return true;
    }

    void ClearWall()
    {
        if (wallA) wallA.Destroy();
        if (wallB) wallB.Destroy();
        if (capA) capA.Destroy();
        if (capB) capB.Destroy();
        capA = null;
        capB = null;
        wallA = null;
        wallB = null;
        receiver = null;
        wallCode = 0;
        capCode = 0;
        faceCode = 0;
        faceScale = 1.;
        probeTime = 0;
    }

    // Only the close controller traces. An unobstructed ray costs one
    // trace every three tics. Recompute the plane distance every tic.
    void ProbeWall(Vector3 placement, double width, int heading, int reach)
    {
        wallCode = 0;
        capCode = 0;
        faceCode = 0;
        faceScale = 1.;
        if (width <= 0 || reach < 56 || abs(pitch) > .01 || coverage < .99) return;
        if (probeTime <= level.time || (master.pos.xy-lastProbe).Length()>5 ||
            (lastCast-drift).Length()>.10)
        {
            receiver = null;
            lastProbe = master.pos.xy;
            lastCast = drift;
            probeTime = level.time+3;
            FLineTraceData probe;
            if (master.LineTrace(atan2(drift.y,drift.x),145*width,0,
                TRF_ABSPOSITION|TRF_THRUACTORS,master.floorz+4,lastProbe.x,lastProbe.y,probe)
                && probe.HitLine && !probe.NumPortals && !probe.Hit3DFloor)
                receiver = probe.HitLine;
        }
        if (!receiver) return;
        Vector2 along = receiver.delta.Unit();
        Vector2 n = (-along.y,along.x);
        double dist = (receiver.v1.p-placement.xy) dot n;
        if (dist<0) { n = -n; dist = -dist; }
        if (dist>100*width || (drift dot n)<.18 ||
            ((receiver.v1.p-master.pos.xy) dot n)<=0) return;
        Vector2 foot = placement.xy+n*dist;
        // A ray must still intersect this finite segment after moving.
        double hit = ((foot-receiver.v1.p) dot along) + dist*(drift dot along)/(drift dot n);
        if (hit < -1 || hit > receiver.delta.Length()+1) { probeTime=0; return; }
        wallFacing = atan2(-n.y,-n.x);
        wallOrigin = (foot.x-.35*n.x,foot.y-.35*n.y,placement.z);
        double rel = deltaangle(master.angle,wallFacing+180);
        int normalBin = (int(floor(rel*32./360.+.5))+32)%32;
        int offsetBin = int(clamp(dist/(4.*width)+.5,0.,25.));
        // A hit is always in the forward half-circle of the normal.
        // Store relative heading to make room for a third receiving plane.
        int h = ((heading+2)/4)%64;
        int relative = (h-normalBin*2+64+16)%64;
        if (relative >= 32) return;
        int r = clamp((reach+8)/17,3,15);
        int sampleCode = ((normalBin*13+r-3)*32+relative);
        int faceBin = 26+offsetBin;
        if (receiver.backsector)
        {
            // Accept only a real, flat floor rise, never a closed door,
            // midtexture or ceiling. Check both sides in either line order.
            let high = receiver.frontsector;
            let low = receiver.backsector;
            if (high.floorplane.ZatPoint(foot) < low.floorplane.ZatPoint(foot))
            {
                high = receiver.backsector;
                low = receiver.frontsector;
            }
            double topZ = high.floorplane.ZatPoint(foot);
            double rise = topZ-master.floorz;
            if (abs(low.floorplane.ZatPoint(foot)-master.floorz)>.1 ||
                abs(high.floorplane.normal.z-1.)>.0001 ||
                high.ceilingplane.ZatPoint(foot)<=topZ ||
                rise<8. || rise>32.*width || offsetBin>13) return;
            int heightBin = clamp(int(rise/(8.*width)+.5),1,4);
            faceBin = 78+(heightBin-1)*14+offsetBin;
            faceScale = rise/(8.*width*heightBin);
            // At height z the same ray lands z*cast closer to the lamp.
            // Use the rounded values that the fragment shader will decode.
            double phi = master.angle+h*360./64.;
            Vector2 shift = (cos(phi),sin(phi))*(r*.06*rise);
            capOrigin = placement+(-shift.x,-shift.y,rise);
            int capBin = int(clamp((dist+(shift dot n))/(4.*width)+.5,0.,25.));
            capCode = 1+((52+capBin)*13312+sampleCode);
        }
        wallCode = 1+offsetBin*13312+sampleCode;
        faceCode = 1+faceBin*13312+sampleCode;
    }

    int PlaneColor(int poseID, int planeCode)
    {
        int bits = (planeCode-1)*9+poseID%9;
        return ((bits/247)<<8) | (9+bits%247);
    }

    TAARammerBlendShade WallSlot(TAARammerBlendShade target, TAARammerBlendShade source, bool cap = false)
    {
        int code = cap ? capCode : faceCode;
        if (!source || !source.slotValid || !code)
        {
            if (target) { target.alpha=0; target.bInvisible=true; }
            return target;
        }
        if (!target)
        {
            target = TAARammerBlendShade(Actor.Spawn(AtlasPeerClass(),wallOrigin));
            if (!target) return null;
            target.master = master;
            target.atlasPeerOnly = true;
            target.atlasPeerOwner = self;
            target.bFlatSprite = cap;
            target.bWallSprite = !cap;
            target.SetShaderStyle(true);
            target.bInterpolateAngles = false;
        }
        target.sprite = source.sprite;
        target.frame = source.frame;
        target.scale = source.scale;
        if (!cap) target.scale.y *= faceScale;
        target.angle = cap ? angle : wallFacing;
        target.pitch = 0;
        target.roll = 0;
        target.SetOrigin(cap ? capOrigin : wallOrigin,false);
        target.SetShade(color(PlaneColor(source.shaderPoseID,code)));
        target.alpha = source.alpha;
        target.bInvisible = false;
        return target;
    }

    void PlaceShaderSlot(TAARammerBlendShade slot, double width, double opacity,
                         int heading, int reach, Vector3 placement, bool smoothMove)
    {
        if (!slot) return;
        if (slot.slotValid)
        {
            // Fixed RGB contains only independent shadow parameters, not
            // lighting. Fullbright keeps sector sprite color from changing it.
            if (wallCode) slot.SetShade(color(PlaneColor(slot.shaderPoseID,wallCode)));
            else slot.SetShade(color((heading<<16)|(reach<<8)|(slot.shaderPoseID%9)));
        }
        slot.alpha = slot.slotValid ? opacity : 0.;
        // UZDoom decides visibility from its interpolated alpha, not from
        // current-tic alpha. Don't set INVISIBLE on a slot still fading out.
        slot.bInvisible = !slot.slotValid;
        double sizeNow = width*AtlasScale(80);
        slot.scale = (sizeNow,sizeNow);
        if (slot != self)
        {
            slot.angle = angle;
            slot.pitch = pitch;
            slot.roll = roll;
            slot.SetOrigin(placement+(0,0,.025),smoothMove);
        }
    }

    bool RenderShaderAtlas(double width, double strength, Vector3 placement, bool smoothMove)
    {
        int poseID = ShaderPoseIndex();
        if (poseID < 0 || !AdvanceShaderPose(poseID)) return false;
        double direction = (atan2(drift.y,drift.x)-master.angle)*256./360.;
        int heading = (int(floor(direction+0.5))%256+256)%256;
        int reach = int(clamp(drift.Length()/AtlasSlope(AtlasElevations()),0.,1.)*255.+0.5);
        if (lastAtlasMode == 4) ProbeWall(placement,width,heading,reach);
        PlaceShaderSlot(self,width,MaskAlpha(strength,1.-blendWeight),heading,reach,placement,smoothMove);
        PlaceShaderSlot(atlasPeer,width,MaskAlpha(strength,blendWeight),heading,reach,placement,smoothMove);
        if (lastAtlasMode == 4)
        {
            wallA = WallSlot(wallA,self);
            wallB = WallSlot(wallB,atlasPeer);
            capA = WallSlot(capA,self,true);
            capB = WallSlot(capB,atlasPeer,true);
        }
        return true;
    }

    override bool RenderAtlas(double width, double strength, Vector3 placement, bool smoothMove)
    {
        int mode = AtlasMode();
        if (lastAtlasMode != mode)
        {
            ResetAtlas(false);
            lastAtlasMode = mode;
        }

        if (mode == 3 || mode == 4) return RenderShaderAtlas(width,strength,placement,smoothMove);
        PickTargets(drift);

        // Mode 2 is a diagnostic: same denser atlas, without interpolation.
        if (mode == 2)
        {
            if (WantedWeight(self) <= 0 || atlasVariant != wantedA)
                if (!LoadSlot(self,wantedA)) return false;
            PlaceSlot(self,width,strength,placement,smoothMove);
            return true;
        }

        if (!AdvanceBlend()) return false;
        PlaceSlot(self,width,MaskAlpha(strength,1.-blendWeight),placement,smoothMove);
        PlaceSlot(atlasPeer,width,MaskAlpha(strength,blendWeight),placement,smoothMove);
        return true;
    }
}
