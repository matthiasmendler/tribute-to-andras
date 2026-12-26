class TTAPulseLensFX : EventHandler
{
    override void WorldTick()
    {
        ProjectPulses(ThinkerIterator.Create("TTAResonatorPulse"), "ResonatorLensing", 0);
        ProjectPulses(ThinkerIterator.Create("TTABubbletronPulse"), "BubbletronLensing", TTABubbletronPulse.LensRadius);
    }

    // Keep a separate four-lens budget per pass. A zero override uses the actor radius.
    void ProjectPulses(ThinkerIterator it, String shaderName, double radiusOverride)
    {
        Vector3 spots[4];
        for (int i=0;i<4;i++) spots[i]=(0,0,0);
        Actor eye=players[consoleplayer].camera;
        if (eye)
        {
            double yawDeg=eye.angle;
            double pitchDeg=eye.pitch;
            double stretch=level.pixelstretch;
            double eyeZ=eye.pos.z+eye.height*0.75;
            if (eye==players[consoleplayer].mo) eyeZ=players[consoleplayer].viewz;
            pitchDeg=atan2(sin(pitchDeg)*stretch,cos(pitchDeg));
            double focal=0.66666667/tan(clamp(players[consoleplayer].fov,10.0,170.0)*0.5);
            int vx,vy,vw,vh;
            [vx,vy,vw,vh]=Screen.GetViewWindow();
            double sh=max(1.0,Screen.GetHeight());
            double cx=(vx+0.5*vw-0.5*Screen.GetWidth())/sh;
            double cy=0.5-(vy+0.5*vh)/sh;
            focal*=vw/max(1.0,Screen.GetWidth());
            Actor orb;
            while ((orb=Actor(it.Next()))!=null)
            {
                if (!orb.bMissile) continue;
                Vector3 v=eye.Vec3To(orb);
                v.z=(v.z+eye.pos.z-eyeZ+orb.height*0.5)*stretch;
                double ahead=v.x*cos(yawDeg)+v.y*sin(yawDeg);
                double depth=ahead*cos(pitchDeg)-v.z*sin(pitchDeg);
                if (depth<=10) continue;
                double k=focal/depth;
                double sx=cx+(v.x*sin(yawDeg)-v.y*cos(yawDeg))*k;
                double sy=cy+(v.z*cos(pitchDeg)+ahead*sin(pitchDeg))*k;
                double r=min(0.10,(radiusOverride > 0 ? radiusOverride : orb.radius)*2.0*k);
                if (r<0.002 || r<=spots[3].z || abs(sx)>1.8+r*3 || abs(sy)>0.5+r*3) continue;
                if (!eye.CheckSight(orb)) continue;
                int idx=3;
                while (idx>0 && spots[idx-1].z<r) { spots[idx]=spots[idx-1]; idx--; }
                spots[idx]=(sx,sy,r);
            }
        }
        PPShader.SetUniform3f(shaderName,"rzLensA",spots[0]);
        PPShader.SetUniform3f(shaderName,"rzLensB",spots[1]);
        PPShader.SetUniform3f(shaderName,"rzLensC",spots[2]);
        PPShader.SetUniform3f(shaderName,"rzLensD",spots[3]);
        PPShader.SetEnabled(shaderName,spots[0].z>0);
    }
    override void WorldUnloaded(WorldEvent e)
    {
        PPShader.SetEnabled("ResonatorLensing",false);
        PPShader.SetEnabled("BubbletronLensing",false);
    }
}
