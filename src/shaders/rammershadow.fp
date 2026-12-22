// Rammer GPU directional atlas. One render-time bilinear interpolation over
// two angles and two ray slopes. All four samples use identical world space.
// A fullbright stencil supplies per-actor heading/reach/pose through RGB;
// the actual output stays black and uses normal translucent compositing.
const float taaTile = 64.0;
const float taaExtent = 3.5;
const float taaSlopes[6] = float[6](0.0,0.12,0.28,0.45,0.68,0.90);
const float taaScales[6] = float[6](1.65,1.85,2.15,2.5,3.0,3.5);

float taaMask(int pose, int tier, int heading, vec2 localUV)
{
    // Every baked elevation has its own world-space texel size. Remap the
    // carrier UV before taking the sample; do not stretch the monsters' feet.
    vec2 uv = vec2(0.5) + localUV * (taaExtent/taaScales[tier]);
    if (any(lessThan(uv,vec2(0.0))) || any(greaterThan(uv,vec2(1.0)))) return 0.0;
    int variant = tier == 0 ? 0 : 1+(tier-1)*16+heading;
    ivec2 origin = (ivec2(pose%3,pose/3)*9 + ivec2(variant%9,variant/9))*64;
    // Explicit bilinear interpolation (including in nearest-pixel texture
    // modes). Sampling within a tile also prevents mip / atlas edge bleed.
    vec2 pixel = clamp(uv*taaTile-0.5,vec2(0.0),vec2(63.0));
    ivec2 p = ivec2(floor(pixel));
    ivec2 q = min(p+ivec2(1),ivec2(63));
    vec2 f = fract(pixel);
    float a = texelFetch(taaShadowAtlas,origin+p,0).a;
    float b = texelFetch(taaShadowAtlas,origin+ivec2(q.x,p.y),0).a;
    float c = texelFetch(taaShadowAtlas,origin+ivec2(p.x,q.y),0).a;
    float d = texelFetch(taaShadowAtlas,origin+q,0).a;
    return mix(mix(a,b,f.x),mix(c,d,f.x),f.y);
}

vec4 ProcessTexel()
{
    vec3 encoded = floor(uObjectColor.rgb*255.0+0.5);
    float heading = encoded.r / 16.0;
    float reach = encoded.g * (0.90/255.0);
    int pose = clamp(int(encoded.b),0,8);
    int h0 = int(floor(heading)) % 16;
    int h1 = (h0+1)%16;
    float u = fract(heading);
    int low = 0;
    for (int t = 1; t < 5; ++t) if (reach > taaSlopes[t]) low = t;
    int high = low+1;
    float v = clamp((reach-taaSlopes[low])/(taaSlopes[high]-taaSlopes[low]),0.0,1.0);
    vec2 localUV = vTexCoord.st-vec2(0.5);
    float a = taaMask(pose,low,h0,localUV);
    if (low != 0 && u > 0.0) a = mix(a,taaMask(pose,low,h1,localUV),u);
    if (v > 0.0)
    {
        float b = taaMask(pose,high,h0,localUV);
        if (u > 0.0) b = mix(b,taaMask(pose,high,h1,localUV),u);
        a = mix(a,b,v);
    }
    // Modest edge contrast recovery compensates for the softness of mixing
    // silhouettes, without pushing the core beyond the original mask values.
    a = mix(a,0.9*smoothstep(0.0,0.9,a),0.18);
    // Increase shadow density without clipping the core or the penumbra.
    a += 0.40*a*(1.0-a);
    return vec4(0.0,0.0,0.0,a);
}
