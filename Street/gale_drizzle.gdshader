shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never;
uniform float clock_time;
varying vec4 seed;
varying float life;
void vertex(){
	seed=INSTANCE_CUSTOM;
	life=fract(seed.x+clock_time*(.932+.485*seed.z));
	VERTEX.y=5.71*(1.-life)+VERTEX.y*(.222+.324*seed.y);
	VERTEX.x=VERTEX.x*(.018+.019*seed.y)+(5.71-VERTEX.y)*(.162+.04*seed.w);
}
void fragment(){
	float v=1.-abs(UV.y*2.-1.);
	float h=1.-abs(UV.x*2.-1.);
	float fade=smoothstep(.012,.14,life)*(1.-smoothstep(.86,.998,life));
	ALBEDO=vec3(.45,.741,.962);
	ALPHA=fade*min(1.,2.*v)*h*(.186+.27*seed.w);
}
