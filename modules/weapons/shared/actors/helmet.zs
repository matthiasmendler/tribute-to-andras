class TTAFlightHelmet : Inventory
{
    Default
    {
        Tag "Flight Helmet";
        Inventory.PickupMessage "Flight helmet online. Use Mark Target to lock on.";
        Inventory.MaxAmount 1;
        +INVENTORY.UNDROPPABLE
        +FLOATBOB
    }
    States
    {
    Spawn:
        TFHL A -1;
        Stop;
    }

    Actor marked;
    Vector3 lead;
    bool solution;
    Vector2 trail[4];
    int sampleIndex;

    bool Eligible(Actor a)
    {
        return a && a.bIsMonster && !a.bFriendly && a.bShootable && a.health > 0;
    }

    // Only search on a button press. Expand the target's cylinder by 3 degrees.
    void Acquire()
    {
        marked = null;
        solution = false;
        double nearest = 8192;
        let it = ThinkerIterator.Create("Actor");
        Actor a;
        while ((a = Actor(it.Next())) != null)
        {
            if (!Eligible(a)) continue;
            Vector3 v = owner.Vec3To(a);
            v.z += owner.pos.z - owner.player.viewz;
            double distance = v.xy.length();
            if (distance >= nearest) continue;
            double ahead = v.x*cos(owner.angle) + v.y*sin(owner.angle);
            double side = v.x*sin(owner.angle) - v.y*cos(owner.angle);
            if (ahead <= 0 || abs(side) > a.radius + ahead*tan(3)) continue;
            if (-owner.pitch < atan2(v.z, ahead)-3 ||
                -owner.pitch > atan2(v.z+a.height, ahead)+3) continue;
            if (!owner.CheckSight(a)) continue;
            marked = a;
            nearest = distance;
        }
        if (marked)
            for (int i=0;i<4;i++) trail[i] = marked.pos.xy;
    }

    // Primary fire states can run arbitrary code. Map them to projectile
    // classes so speed changes in their defaults are picked up automatically.
    double PrimarySpeed(Weapon gun)
    {
        class<Actor> shot;
        if (gun is "TTABubbletron") shot = "TTABubbletronPulse";
        else if (gun is "TTAResonator") shot = "TTAResonatorPulse";
        else if (gun is "RocketLauncher") shot = "Rocket";
        else if (gun is "PlasmaRifle") shot = "PlasmaBall";
        else if (gun is "BFG9000") shot = "BFGBall";
        else return 0;
        return GetDefaultByType(GetReplacement(shot)).Speed;
    }

    override void DoEffect()
    {
        if (!marked) return;
        if (!owner.player || owner.health <= 0 || !Eligible(marked) || !owner.CheckSight(marked))
        {
            marked = null;
            return;
        }
        Vector3 center = owner.Vec3To(marked);
        center.z += owner.pos.z + marked.height*0.5 - owner.player.viewz;
        // A_Chase steps can change position directly with zero velocity.
        // Average one four-tic walk frame, rejecting teleport-sized jumps.
        Vector3 motion = marked.vel;
        Vector2 walk = (marked.pos.xy - trail[sampleIndex])*0.25;
        trail[sampleIndex] = marked.pos.xy;
        sampleIndex = (sampleIndex+1)%4;
        if (motion.xy.lengthSquared() < 0.0001 && walk.length() <= marked.Speed)
        {
            motion.x = walk.x;
            motion.y = walk.y;
        }
        double pace = PrimarySpeed(owner.player.ReadyWeapon);
        lead = (0,0,0);
        solution = true;
        if (pace <= 0) return;
        Vector3 aim;
        double ticks;
        [aim,ticks] = TTASightPrediction.Predict((0,0,0),center,motion,pace);
        solution = ticks >= 0;
        if (solution) lead = aim - center;
    }
}

class TTAHelmetHUD : EventHandler
{
    override void WorldLoaded(WorldEvent e)
    {
        // Keep the Vault playable without the weapons package. Place the
        // helmet in the first supply bay, between the co-op starts and ammo.
        if (!e.IsSaveGame && !e.IsReopen && level.MapName ~== "TESTMAP" &&
            level.LevelName ~== "Violet Vault Resonance")
            Actor.Spawn("TTAFlightHelmet",(0,-15200,Actor.ONFLOORZ));
    }

    // A stock Doom profile already binds Mouse3 to +zoom, so defaultbind
    // leaves it alone. Respect custom bindings and explicit mark keys.
    override bool InputProcess(InputEvent e)
    {
        if (e.Type != InputEvent.Type_KeyDown || e.KeyScan != InputEvent.Key_Mouse3 ||
            !(Bindings.GetBinding(e.KeyScan) ~== "+zoom")) return false;
        let pawn = players[consoleplayer].mo;
        if (!pawn || !pawn.FindInventory("TTAFlightHelmet")) return false;
        Array<int> keys;
        Bindings.GetAllKeysForCommand(keys,"tta_mark");
        if (keys.Size() > 0) return false;
        SendNetworkEvent("tta_mark");
        return true;
    }

    override void NetworkProcess(ConsoleEvent e)
    {
        if (e.Name != "tta_mark" || e.Player < 0 || e.Player >= MAXPLAYERS) return;
        let pawn = players[e.Player].mo;
        if (!pawn || pawn.health <= 0) return;
        let helmet = TTAFlightHelmet(pawn.FindInventory("TTAFlightHelmet"));
        if (helmet) helmet.Acquire();
    }

    ui Vector3 Project(RenderEvent e, Vector3 v, double focal)
    {
        double stretch = level.pixelstretch;
        double pitch = atan2(sin(e.ViewPitch)*stretch,cos(e.ViewPitch));
        v.z *= stretch;
        double ahead = v.x*cos(e.ViewAngle)+v.y*sin(e.ViewAngle);
        double depth = ahead*cos(pitch)-v.z*sin(pitch);
        if (depth <= 1) return (0,0,0);
        double k = focal/depth;
        double x = v.x*sin(e.ViewAngle)-v.y*cos(e.ViewAngle);
        double y = -v.z*cos(pitch)-ahead*sin(pitch);
        return (x*k,y*k,k);
    }

    ui void Stroke(Vector2 a, Vector2 b, double size)
    {
        Screen.DrawThickLine(a.x,a.y,b.x,b.y,8*size,0x821aff,38);
        Screen.DrawThickLine(a.x,a.y,b.x,b.y,5*size,0xa248ff,78);
        Screen.DrawThickLine(a.x,a.y,b.x,b.y,3*size,0xcb8aff,130);
        Screen.DrawThickLine(a.x,a.y,b.x,b.y,1.4*size,0xffffff,190);
    }

    override void RenderOverlay(RenderEvent e)
    {
        let pawn = players[consoleplayer].mo;
        if (!pawn || e.Camera != pawn || automapactive) return;
        let helmet = TTAFlightHelmet(pawn.FindInventory("TTAFlightHelmet"));
        if (!helmet || !helmet.marked) return;
        let enemy = helmet.marked;
        int x,y,w,h;
        [x,y,w,h] = Screen.GetViewWindow();
        double focal = min(w*0.5,Screen.GetHeight()*w*0.666667/Screen.GetWidth())
                     / tan(clamp(players[consoleplayer].fov,10.,170.)*0.5);
        Vector2 mid = (x+w*0.5,y+h*0.5);
        Vector3 center = enemy.pos - e.ViewPos;
        center.z += enemy.height*0.5;
        Vector3 p = Project(e,center,focal);
        if (p.z <= 0 || abs(p.x)>w*0.5 || abs(p.y)>h*0.5) return;
        double size = max(0.8,h/800.);
        Vector2 start = mid+p.xy;
        double rx = max(14*size,enemy.radius*p.z+4*size);
        double ry = max(14*size,enemy.height*level.pixelstretch*p.z*0.5+4*size);
        double arm = min(19*size,min(rx,ry)*0.46);
        for (int i=0;i<4;i++)
        {
            int dx = (i&1) ? 1 : -1;
            int dy = (i&2) ? 1 : -1;
            Vector2 corner = start+(dx*rx,dy*ry);
            Stroke(corner,corner-(dx*arm,0),size);
            Stroke(corner,corner-(0,dy*arm),size);
        }
        if (!helmet.solution) return;
        Vector3 q = Project(e,center+helmet.lead,focal);
        if (q.z <= 0 || abs(q.x)>w*0.5 || abs(q.y)>h*0.5) return;
        Vector2 delta = q.xy-p.xy;
        if (delta.length()>2*size) Stroke(start+delta*0.25,start+delta*0.75,size);
        Vector2 endPoint = mid+q.xy;
        Vector2 prev = endPoint+(9*size,0);
        for (int j=1;j<=32;j++)
        {
            double theta = j*11.25;
            Vector2 pt = endPoint+(cos(theta),sin(theta))*(9*size);
            Stroke(prev,pt,size);
            prev = pt;
        }
    }
}
