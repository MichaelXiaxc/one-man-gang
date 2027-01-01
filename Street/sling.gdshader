shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform float t;
uniform float left;
uniform float right;
uniform float dent;
uniform float sag;
uniform float loose;
uniform float taut;
uniform float flutter;
uniform float reach;
varying float shade;
void vertex(){
    float u=VERTEX.x+.5;
    float w=VERTEX.z;
    float v=sin(u*3.14159265);
    float edge=smoothstep(.19,.5,abs(w));
    float crease=sin(29.*u+2.1*w+sin(3.*t))+cos(42.*w+t);
    float pleat=.36*edge+.23*(1.-taut);
    VERTEX.x*=reach;
    VERTEX.z*=1.79+taut*.38+.36*v-.81*(1.-taut)*(1.-v);
    float fold=loose*pow(max(.0,v),.66);
    VERTEX.z*=1.-.46*fold;
    VERTEX.z+=fold*.156*sin(4.6*u+3.5*w+t*2.);
    VERTEX.y=max(.064, mix(left,right,u)-v*(sag+dent)-pleat*edge*mix(left,right,u)+.055*pleat*crease+flutter*sin(t*11.-u*12.+w*7.));
    VERTEX.y+=fold*(.101+.096*crease*.5+.045*sin(22.*u+6.2*w+t*3.));
    shade=.96-.177*loose+(.066+pleat*.09)*crease-.081*v-.11*edge+.115*taut;
    NORMAL=normalize(vec3((sag+dent)*cos(u*3.141593)+left-right,1.,edge*sign(w)*pleat));
}
float band(float k,float m){return 1.-smoothstep(m-.004,m+.004,abs(k));}
void fragment(){
    vec2 q=abs(UV-.5);
    float edge=max(q.x,q.y);
    vec2 weave=sin(UV*vec2(43.982,31.4159));
    float gingham=.5+.24*weave.x+.24*weave.y;
    vec3 textile=mix(vec3(.54,.012,.042),vec3(1.,.229,.166),gingham);
    float satin=max(band(edge-.392,.0164),band(edge-.472,.023));
    float thread=band(edge-.432,.008);
    vec2 crossstitch=fract(UV*vec2(7.,5.))-.5;
    float motif=band(abs(crossstitch.x)+abs(crossstitch.y)-.262,.045);
    float dotty=1.-smoothstep(.071,.106,length(crossstitch));
    vec3 cream=vec3(1.,.91,.67);
    vec3 gold=vec3(1.,.573,.186);
    vec3 color=mix(textile,cream,max(satin,(.56*motif+dotty)*(1.-smoothstep(.34,.36,edge))));
    color=mix(color,gold,thread);
    ALBEDO=color*shade;
    ROUGHNESS=.89;
    SPECULAR=.16;
    EMISSION=color*.083;
}
