shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx;
uniform vec4 pulses[12]; // x, z, radius, amplitude
uniform vec2 course[12];
uniform vec2 extent;
uniform float frame;
varying vec2 q;
varying float crest;
varying float fizz;
void vertex(){
    q=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    float up=.0;
    float lace=.0;
    for (int i=0;i<12;i++){
        vec4 p=pulses[i];
        if (p.w<=.0001) continue;
        vec2 r=q-p.xy;
        float d=length(r);
        float h=d-p.z;
        vec2 axis=r/max(d,.01);
        float a=p.w*max(.16,1.+dot(axis,course[i])*.916)/(1.+d*.053);
        up+=a*((1.-smoothstep(.0,1.31,abs(h)))-.39*(1.-smoothstep(.0,.76,abs(h+1.14))));
        lace+=a*(1.-smoothstep(.02,.194,abs(h)));
    }
    crest=up;
    fizz=lace;
    VERTEX.y+=up+.017*sin(3.85*q.x+frame)*sin(2.89*q.y+frame);
}
float scrim(vec2 p,float t){
    return pow(1.-abs(.51*sin(p.x+.94*sin(p.y+t))+.46*sin(p.y+.91*cos(p.x+t*.55))),6.);
}
void fragment(){
    float t=frame;
    vec2 edge=extent*(.5-abs(UV-.5));
    float line=1.-smoothstep(.018,.081,min(edge.x,edge.y));
    vec2 p=q*vec2(2.16,3.7)+vec2(sin(q.y*.83+.572*t)+.54*sin(q.x*2.22-t*.672),sin(q.x*2.21+t*.22)+.31*cos(q.y*1.73+t*.74));
    float glare=scrim(p,t*.557)*.664+scrim(p.yx*vec2(1.327,1.172),-t*.663)*.446;
    float d=sin(t*1.9+q.y*6.+.83*sin(p.x))+.79*sin(11.82*q.y+t+1.18*cos(p.x));
    float surf=clamp(line*.43+smoothstep(.13,.29,crest)*.33+fizz*2.85,0.,1.);
    vec3 blue=mix(vec3(.004,.233,.385),vec3(.016,.56,.59),.5+.25*sin(.766*p.x+t*.45)+.142*d);
    blue+=vec3(.037,.237,.244)*glare+vec3(.4,.6,.625)*smoothstep(1.673,1.802,d);
    ALBEDO=mix(blue,vec3(.63,1.,.98),surf);
    EMISSION=ALBEDO*(.17+.33*surf);
    ROUGHNESS=.248;
    ALPHA=.63+.348*surf;
}
