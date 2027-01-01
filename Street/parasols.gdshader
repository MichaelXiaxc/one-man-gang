shader_type spatial;
render_mode cull_disabled,unshaded,depth_draw_never,shadows_disabled;
uniform float yaw;
uniform float clock;
uniform float roof;
uniform vec4 ink : source_color=vec4(.045,.128,.37,.59);
void fragment(){
    vec2 p=UV*2.-1.;
    float a=atan(p.y,p.x)+yaw;
    float r=length(p);
    float e=r-.023*cos(12.*a);
    float pupil=smoothstep(.996,.133,e);
    float edge=1.-smoothstep(.949,1.04,e);
    float ribs=pow(.5+.5*cos(a*12.),12.)*.147;
    float lacing=.032*sin(53.*p.y+clock)*sin(61.*p.x);
    ALBEDO=ink.rgb;
    float box=max(abs(p.x),abs(p.y));
    float awning=(1.-smoothstep(.94,1.0,box))*(.96-.063*smoothstep(.14,.84,sin(53.*p.x)));
    ALPHA=ink.a*mix(edge*clamp(.843+ribs+lacing+.17*pupil,.0,1.),awning,roof);
}
