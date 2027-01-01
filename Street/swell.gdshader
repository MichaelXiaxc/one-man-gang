shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform vec4 rings[12];
uniform vec4 vectors[12];
uniform int total;
uniform float seconds;
uniform bool lantern = false;
varying vec2 wpos;
varying vec3 peak;
void vertex(){
    wpos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    vec3 changes=vec3(0.);
    for(int j=0;j<total;j++) {
        vec4 ring=rings[j];
        vec4 flow=vectors[j];
        vec2 delta=wpos-ring.xy;
        float r=max(.001,length(delta));
        float front=r-ring.z;
        if(front>1.23 || front< -2.08)continue;
        float rot=abs(dot(flow.xy,delta/r)-.075);
        float amp=ring.w*(1.-smoothstep(1.379,mix(6.998,9.476,flow.z),r))*mix(1.-smoothstep(.227,.823,rot),1.,flow.z);
        float ridge=1.-smoothstep(.0,.883,abs(front));
        float lip=1.-smoothstep(.0,.317,abs(front-.143));
        float swell=sin(4.253*front+1.264)*exp(-abs(front)*1.532);
        changes.x+=(swell*.22+ridge*.19)*amp;
        changes.y+=lip*amp;
        changes.z+=(1.-smoothstep(.0,1.771,abs(front+.246)))*amp;
    }
    peak=changes;
    VERTEX.y+=clamp(changes.x,-.111,.673);
}
float hash(vec2 p){
    vec3 b=fract(vec3(p.xyx)*vec3(.1921,.1327,.1428));
    b+=dot(b,b.zyx+21.07);
    return fract((b.x+b.y)*b.z);
}
void fragment(){
    vec2 p=wpos;
    if(lantern){
        if(p.x< -9.69||p.x>6.59||p.y>3.395||p.y< -5.29||p.y>1.17341*(p.x+9.7)-.66||p.y> -1.31428*(p.x-6.6)-1.2)discard;
    } else if(abs(p.x)>9.988||p.y>4.386||p.y< -5.393||p.y>1.12*(p.x+10.)-1.217||p.y> -1.06667*(p.x-10.)-2.02)discard;
    float fleck=hash(floor((p+vec2(seconds*.35,sin(p.x+seconds)*.05))*vec2(12.,14.)));
    float curve=sin(p.x*12.7+seconds*5.8+p.y*19.1)*.107;
    vec3 deep=vec3(.029,.159,.432);
    vec3 sky=vec3(.029,.691,.881);
    vec3 sea=mix(deep,sky,smoothstep(.011,.284,peak.x));
    if(lantern)sea=mix(vec3(.028,.113,.241),vec3(.035,.74,.697),smoothstep(.01,.294,peak.x));
    float white=smoothstep(.272,.677,peak.y+curve+.309*fleck)*smoothstep(.038,.174,peak.y);
    sea=mix(sea,vec3(.793,.971,1.),white);
    if(OUTPUT_IS_SRGB)sea=pow(sea,vec3(.684));
    ALBEDO=sea;
    ALPHA=clamp(peak.z*.437+peak.x*.821+white,.0,.934);
}
