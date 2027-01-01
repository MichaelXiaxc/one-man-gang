shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform vec3 ink:source_color;
uniform vec3 cream:source_color;
uniform float roll;
uniform float exchange;
uniform float phase;
uniform float length_m;
uniform float speed;
varying float lightness;
void vertex(){
    float p=VERTEX.z;
    float edge=abs(UV.x-.5)*2.;
    float seam=sin((p+roll)*23.12)*(.004+.02*speed);
    float r=exp(-3.27*abs(p-exchange));
    float bump=.225*r+.116*speed*edge*(.5+.5*sin(p*8.-phase*23.));
    VERTEX.y+=seam+bump;
    VERTEX.x+=.028*sin(phase*36.+p*7.)*speed;
    lightness=.96+seam*3.12+.211*r-.082*edge;
}
float inside(float v){return 1.-smoothstep(-.006,.006,v);}
void fragment(){
    float x=UV.x-.5;
    float u=(UV.y-.5)*length_m-roll;
    vec2 q=vec2(x,fract(u*1.36)-.5);
    float h=abs(x);
    float w=length(q*vec2(1.4,1.));
    float a=atan(q.y,q.x+.003);
    float star=inside(w-.132-.04*sin(6.*a));
    float vane=inside(abs(h-.34)-.012);
    float border=inside(abs(h-.426)-.032);
    float pips=inside(abs(h-.455)-.018)*smoothstep(.03,.18,cos(u*32.));
    vec3 color=mix(ink,cream,max(vane,star*.731));
    color=mix(color,vec3(.99,.607,.2),max(border,pips));
    color*=lightness+.026*sin(u*137.);
    ALBEDO=color;
    EMISSION=color*.062;
    SPECULAR=.32;
    ROUGHNESS=.638;
}
