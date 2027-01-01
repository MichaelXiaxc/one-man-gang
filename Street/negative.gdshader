shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
uniform float t;
uniform float exposed;
uniform float flash;
uniform float end;
uniform float error;
void fragment(){
    float v=1.-UV.y;
    float u=abs(UV.x-.5)*2.;
    float w=.128+v*.854;
    float n=u/max(.1,w);
    float lip=1.-smoothstep(.0,.035,abs(w-u));
    float depth=.27+.55*v;
    float scan=.72+.28*sin(44.*t-28.*v);
    float streak=smoothstep(.872,1.,sin(u*43.-v*109.+.14*sin(13.*t)));
    float edge=smoothstep(.67,1.,n);
    vec3 light=mix(vec3(.95,.74,.42),vec3(.28,.95,.92),exposed);
    light=mix(light,vec3(1.,.16,.083),error);
    vec3 color=light*(.72+.15*scan+.21*streak+.52*edge);
    ALBEDO=color+vec3(flash);
    ALPHA=(.17+.18*lip+.16*edge+.29*exposed+flash*.45)*depth*(1.-smoothstep(1.,1.05,n))*(1.-end);
}
