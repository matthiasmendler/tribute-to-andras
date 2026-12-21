vec2 bendLight(vec2 pointUV, vec3 lens)
{
    vec2 delta = pointUV-lens.xy;
    float d2 = dot(delta,delta);
    if (lens.z<=0.0 || d2>=6.76*lens.z*lens.z) return vec2(0.0);
    float r = sqrt(d2)/lens.z;
    // Leave the singularity and its coloured rim intact.
    float ring = smoothstep(0.30,0.47,r)*(1.0-smoothstep(0.47,1.0,r));
    // A broad annulus bends distant edges without moving the original core.
    float field = smoothstep(0.65,1.10,r)*(1.0-smoothstep(1.10,2.60,r));
    float pull = 0.155*field/(1.0+0.60*max(0.0,r-1.10));
    return -delta * (ring*0.218+pull);
}
// Local optical bloom. Preserve the dark glyphs until the pulse crests.
vec3 prismBloom(vec2 scenePoint, vec4 bulb)
{
    if (bulb.w<=0.0) return vec3(0.0);
    vec2 delta = (scenePoint-bulb.xy)/bulb.z;
    float d2 = dot(delta,delta);
    if (d2>=36.0) return vec3(0.0);
    float crest = smoothstep(0.56,1.0,bulb.w);
    float core = exp(-d2*1.35);
    float spill = exp(-d2*0.49);
    float air = exp(-d2*0.105)*(1.0-smoothstep(16.0,36.0,d2));
    return vec3(1.0,0.47,0.10)*bulb.w*(0.66*core+0.13*air)
         + crest*(vec3(1.50,1.36,1.05)*core
                + vec3(1.00,0.62,0.22)*spill
                + vec3(0.31,0.105,0.024)*air);
}

void main()
{
    vec2 dims = vec2(textureSize(InputTexture, 0));
    vec2 p = (TexCoord - vec2(0.5)) * dims / dims.y;
    float r = length(p);
    float edge = min(0.5-abs(TexCoord.x-0.5), 0.5-abs(TexCoord.y-0.5));
    float mask = smoothstep(0.105,0.325,r) * smoothstep(0.0,0.110,edge);
    float wave = sin(27.0*r-cqPhase);
    vec2 shift = p/max(r,0.001) * (wave * mask * (cqLevel > 0.0 ? 0.060 * pow(cqLevel,0.42) : 0.0));
    vec2 lensed = p + shift;
    vec2 bend = bendLight(lensed,sqLensA)+bendLight(lensed,sqLensB)
              + bendLight(lensed,sqLensC)+bendLight(lensed,sqLensD);
    vec2 sourceUV = TexCoord + (shift+bend)*dims.y/dims;
    FragColor = texture(InputTexture, clamp(sourceUV,0.5/dims,1.0-0.5/dims));
    // Follow the same distortion as the underlying image.
    vec2 scenePoint = lensed + bend;
    FragColor.rgb += prismBloom(scenePoint,prGlowA)+prismBloom(scenePoint,prGlowB)
                   + prismBloom(scenePoint,prGlowC)+prismBloom(scenePoint,prGlowD);
}
