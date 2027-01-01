shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

varying vec2 boards;
void vertex() {
    boards = VERTEX.xz;
}

float random(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031,0.1030,0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float noise2(vec2 p) {
    vec2 a=floor(p), b=fract(p);
    b=b*b*(3.-2.*b);
    return mix(mix(random(a),random(a+vec2(1.,0.)),b.x),
               mix(random(a+vec2(0.,1.)),random(a+1.),b.x),b.y);
}

void fragment() {
    // Each plank has its own end grain, a hand-plane bevel and a few
    // irregular growth rings. Texture co-ordinates turn with the wood.
    vec2 p=boards;
    float u=p.x*2.03+.5;
    float i=floor(u);
    float j=random(vec2(i,6.));
    float v=p.y*.292+j;
    float k=random(vec2(i,floor(v)));
    vec2 seam=min(fract(vec2(u,v)),1.-fract(vec2(u,v)))*vec2(.4926,3.425);
    float edge=min(seam.x,seam.y);
    float r=length(p);
    vec2 knot=(fract(vec2(u,v))-vec2(.23+.48*k,.23+.44*j))*vec2(1.65,4.8);
    float burl=exp(-7.*dot(knot,knot));
    float pitch=(p.x+sin(p.y*1.34+i)*.019+cos(p.y*5.39+i)*.006+.023*burl)*36.;
    float pores=noise2(vec2(pitch,p.y*2.7));
    float growth=sin(pitch*4.49+pores+13.*burl);
    float tint=mix(.83,1.19,j)*mix(.93,1.07,k);
    tint*=.84+.24*pores+.082*growth-.28*burl;
    tint*=.57+.43*smoothstep(.003,.021,edge);
    tint+=.13*(1.-smoothstep(.0,.011,abs(edge-.026)));
    vec3 wood=mix(vec3(.177,.042,.024),vec3(.294,.075,.036),.47+.32*noise2(p*.65))*tint;
    // The wheels polish a track just inside the copper binding.
    float polish=smoothstep(3.42,3.82,r)*(1.-smoothstep(3.91,4.0,r));
    float ring=smoothstep(.0,.015,abs(r-3.92))*smoothstep(.0,.018,abs(r-.91));
    wood*=.68+.32*ring;
    ALBEDO=wood;
    EMISSION=wood*.12;
    ROUGHNESS=.72-.26*polish;
    SPECULAR=.30+.06*polish;
}
