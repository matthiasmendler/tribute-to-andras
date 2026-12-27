// Speeds are map units per tic. Arc angle is the total circular sweep in degrees.
// Rotation about the chord does not change the path length.
class TAA_AttackPrediction : Object
{
    static double ScalarProduct(Vector3 p, Vector3 q)
    {
        return p.x*q.x + p.y*q.y + p.z*q.z;
    }

    static double ArcFactor(double sweep)
    {
        double degrees = abs(sweep);
        if (degrees < 0.001) return 1.0;
        return degrees*0.0174532925199433/(2*sin(degrees*0.5));
    }

    // Earliest root inside this one tic, including a grazing intercept.
    static double FirstRoot(double a, double b, double c)
    {
        if (c <= 0) return 0;
        if (abs(a)<0.0000001)
        {
            if (b<0 && -c/b<=1) return -c/b;
            return -1;
        }
        double disc = b*b-4*a*c;
        if (disc<0) return -1;
        double t = (-b-sqrt(disc))/(2*a);
        if (t>=0 && t<=1) return t;
        t = (-b+sqrt(disc))/(2*a);
        if (t>=0 && t<=1) return t;
        return -1;
    }

    static Vector3, double Predict(Vector3 origin, Vector3 targetPos, Vector3 targetVel,
        double initialSpeed, double acceleration=0, double maxSpeed=0,
        double arcAngle=0, int maxTics=105, double launchDelay=0, double speedMultiplier=1,
        double contactRadius=0)
    {
        Vector3 startAim = targetPos + targetVel*launchDelay;
        if (abs(arcAngle)>=360) return startAim, -1.0;
        double factor = ArcFactor(arcAngle);
        double pace = max(0.0,initialSpeed);
        // Contact occurs when travel plus the combined radii reaches the target center.
        double travelled = contactRadius;
        for (int i=0; i<maxTics; i++)
        {
            if (maxSpeed>0) pace=min(maxSpeed,pace);
            double stepLen = pace/factor;
            Vector3 rel = startAim-origin+targetVel*i;
            double part = FirstRoot(ScalarProduct(targetVel,targetVel)-stepLen*stepLen,
                2*(ScalarProduct(rel,targetVel)-travelled*stepLen),ScalarProduct(rel,rel)-travelled*travelled);
            if (part>=0) return startAim+targetVel*(i+part), i+part;
            travelled += stepLen;
            pace = max(0.0,pace*speedMultiplier+acceleration);
        }
        return startAim, -1.0;
    }
}
