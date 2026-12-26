vec2 rzBend(vec2 p, vec3 lens)
{
    vec2 delta=p-lens.xy;
    float d2=dot(delta,delta);
    if(lens.z<=0.0 || d2>=12.25*lens.z*lens.z) return vec2(0.0);
    float r=sqrt(d2)/lens.z;
    float ring=smoothstep(0.45,0.70,r)*(1.0-smoothstep(0.70,1.15,r));
    float field=smoothstep(0.75,1.15,r)*(1.0-smoothstep(1.15,3.50,r));
    float pull=0.36*field/(1.0+0.60*max(0.0,r-1.10));
    return -delta*(ring*0.32+pull)*2.50;
}
void main()
{
    vec2 dims=vec2(textureSize(InputTexture,0));
    vec2 p=(TexCoord-vec2(0.5))*dims/dims.y;
    vec2 bend=rzBend(p,rzLensA)+rzBend(p,rzLensB)+rzBend(p,rzLensC)+rzBend(p,rzLensD);
    FragColor=texture(InputTexture,clamp(TexCoord+bend*dims.y/dims,0.5/dims,1.0-0.5/dims));
}
