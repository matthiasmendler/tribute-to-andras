// GPU pose blending shared by all five monster atlases.
class TAAAtlasShade : TAAGroundShade
{
    const BlendStep = 0.5; // a full crossfade takes two game tics

    TAAAtlasShade atlasPeer;
    bool slotValid, blendReady;
    double blendWeight;
    int lockedDestination;
    int shaderPoseID;
    bool shaderConfigured;
    TAAAtlasShade wallA, wallB, capA, capB;
    Vector3 capOrigin;
    int capCode, faceCode;
    double faceScale;
    Vector3 wallOrigin;
    double wallFacing;
    int wallCode;
    Line receiver;
    Vector2 lastProbe, lastCast;
    int probeTime;
    Line ledge;
    Vector3 edgeSample;
    int edgeExpiry, edgeCode;

    virtual class<Actor> AtlasPeerClass() { return null; }

    virtual int ShaderPoseIndex() { return -1; }
    virtual bool SelectShaderPage(int page) { return false; }

    virtual double AtlasExtent() { return 1.; }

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
        ledge = null;
        edgeExpiry = 0;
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

    bool EnsurePeer()
    {
        if (atlasPeer) return true;
        atlasPeer = TAAAtlasShade(Actor.Spawn(AtlasPeerClass(),pos));
        if (!atlasPeer) return false;
        atlasPeer.master = master;
        atlasPeer.atlasPeerOnly = true;
        atlasPeer.atlasPeerOwner = self;
        atlasPeer.bInvisible = true;
        return true;
    }

    double Approach(double current, double target)
    {
        if (abs(target-current) <= BlendStep) return target;
        return current+(target>current ? BlendStep : -BlendStep);
    }

    double MaskAlpha(double strength, double weight)
    {
        if (weight <= 0.) return 0.;
        if (weight >= 1.) return strength;
        return clamp((1.-(1.-0.65*strength)**weight)/0.65,0.,1.);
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

    bool LoadShaderSlot(TAAAtlasShade slot, int poseID)
    {
        if (!slot || poseID < 0 || !slot.SelectShaderPage(poseID/9)) return false;
        slot.shaderPoseID = poseID;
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

    TAAAtlasShade WallSlot(TAAAtlasShade target, TAAAtlasShade source, bool cap = false)
    {
        int code = cap ? capCode : faceCode;
        if (!source || !source.slotValid || !code)
        {
            if (target) { target.alpha=0; target.bInvisible=true; }
            return target;
        }
        if (!target)
        {
            target = TAAAtlasShade(Actor.Spawn(AtlasPeerClass(),wallOrigin));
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

    // Floors on both sides may share a base sector height while only one
    // side carries the solid bridge deck. Ignore floors above our head.
    double SupportAt(Sector sec, Vector2 point)
    {
        double support = sec.floorplane.ZatPoint(point);
        for (int i=0; i<sec.Get3DFloorCount(); i++)
        {
            let slab = sec.Get3DFloor(i);
            if ((slab.flags & 3) != 3) continue; // FF_EXISTS | FF_SOLID
            double topZ = slab.top.ZatPoint(point);
            if (topZ <= master.floorz+2) support = max(support,topZ);
        }
        return support;
    }

    void ClipLedge(Vector3 placement, double width, int heading, int reach)
    {
        edgeCode = 0;
        if (wallCode || abs(pitch)>.01 || width<=0) return;
        Vector3 here = (master.pos.x,master.pos.y,master.floorz);
        if (level.time>=edgeExpiry || abs(here.z-edgeSample.z)>.5 ||
            (here.xy-edgeSample.xy).Length()>12)
        {
            edgeSample = here;
            edgeExpiry = level.time+12+(phase%5);
            ledge = null;
            double best = width*112+12;
            let it = BlockLinesIterator.Create(master,best);
            while (it.Next())
            {
                let ln = it.curLine;
                if (!ln.frontsector || !ln.backsector || ln.frontsector==ln.backsector) continue;
                double len = ln.delta.Length();
                if (len<.01) continue;
                Vector2 tangent = ln.delta/len;
                Vector2 rel = here.xy-ln.v1.p;
                double span = rel dot tangent;
                if (span<-.01 || span>len+.01) continue;
                Vector2 outward = (-tangent.y,tangent.x);
                double d = -(rel dot outward);
                if (abs(d)>=best) continue;
                Vector2 point = ln.v1.p+tangent*span;
                let nearSec = d>=0 ? ln.frontsector : ln.backsector;
                let farSec = d>=0 ? ln.backsector : ln.frontsector;
                if (abs(SupportAt(nearSec,point)-here.z)>1 ||
                    SupportAt(farSec,point)>here.z-3) continue;
                best = abs(d);
                ledge = ln;
            }
        }
        if (!ledge) return;
        Vector2 along = ledge.delta.Unit();
        double alongEdge = (here.xy-ledge.v1.p) dot along;
        if (alongEdge<-.01 || alongEdge>ledge.delta.Length()+.01)
        {
            // Moving past the end of a bridge can put us on a wider deck.
            edgeExpiry = 0;
            return;
        }
        Vector2 n = (-along.y,along.x);
        if (((ledge.v1.p-here.xy) dot n)<0) n = -n;
        double distance = (ledge.v1.p-placement.xy) dot n;
        if (distance>110*width) return;
        // Nearest bin avoids systematically pulling the silhouette back
        // from the lip by up to two scaled map units.
        int offset = clamp(int(floor(distance/(2.*width)+.5)),0,55);
        double relAngle = deltaangle(master.angle,atan2(n.y,n.x));
        int normal = (int(floor(relAngle*32./360.+.5))+32)%32;
        edgeCode = 1+(((offset*32+normal)*16+(reach+8)/17)*64+((heading+2)/4)%64);
    }

    void PlaceShaderSlot(TAAAtlasShade slot, double width, double opacity,
                         int heading, int reach, Vector3 placement, bool smoothMove)
    {
        if (!slot) return;
        if (slot.slotValid)
        {
            // Fixed RGB contains only independent shadow parameters, not
            // lighting. Fullbright keeps sector sprite color from changing it.
            slot.frame = edgeCode ? 1 : 0;
            if (edgeCode) slot.SetShade(color((edgeCode-1)*9+slot.shaderPoseID%9));
            else if (wallCode) slot.SetShade(color(PlaneColor(slot.shaderPoseID,wallCode)));
            else slot.SetShade(color((heading<<16)|(reach<<8)|(slot.shaderPoseID%9)));
        }
        slot.alpha = slot.slotValid ? opacity : 0.;
        // UZDoom decides visibility from its interpolated alpha, not from
        // current-tic alpha. Don't set INVISIBLE on a slot still fading out.
        slot.bInvisible = !slot.slotValid;
        double sizeNow = width*3.5;
        slot.scale = (sizeNow,sizeNow);
        if (slot != self)
        {
            slot.angle = angle;
            slot.pitch = pitch;
            slot.roll = roll;
            slot.SetOrigin(placement+(0,0,.025),smoothMove);
        }
    }

    override bool RenderAtlas(double width, double strength, Vector3 placement, bool smoothMove)
    {
        width *= AtlasExtent();
        int poseID = ShaderPoseIndex();
        if (poseID < 0 || !AdvanceShaderPose(poseID)) return false;
        double direction = (atan2(drift.y,drift.x)-master.angle)*256./360.;
        int heading = (int(floor(direction+0.5))%256+256)%256;
        int reach = int(clamp(drift.Length()/0.90,0.,1.)*255.+0.5);
        ProbeWall(placement,width,heading,reach);
        ClipLedge(placement,width,heading,reach);
        PlaceShaderSlot(self,width,MaskAlpha(strength,1.-blendWeight),heading,reach,placement,smoothMove);
        PlaceShaderSlot(atlasPeer,width,MaskAlpha(strength,blendWeight),heading,reach,placement,smoothMove);
        wallA = WallSlot(wallA,self);
        wallB = WallSlot(wallB,atlasPeer);
        capA = WallSlot(capA,self,true);
        capB = WallSlot(capB,atlasPeer,true);
        return true;
    }

}
