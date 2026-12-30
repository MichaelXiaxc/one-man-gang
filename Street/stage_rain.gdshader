shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float clock_time;
uniform float canopy;
varying float intensity;
void vertex() {
	vec4 seed = INSTANCE_CUSTOM;
	vec2 ground = vec2((seed.x-.5)*38.,(seed.y-.5)*32.);
	float top = 0.0;
	if(abs(ground.x-1.5) < 10.15 && abs(ground.y+2.1) < 5.95) {
		top = 4.1;
	}
	float y = 10.*fract(seed.w-clock_time*(1.13+seed.z*.23));
	vec3 p = vec3(ground.x+y*.14,y,ground.y);
	vec2 offset = (UV-.5)*vec2(.026,.29+seed.z*.48);
	VERTEX = p + vec3(offset.x-offset.y*.14,-offset.y,0.);
	intensity = (.085+seed.z*.23)*smoothstep(top,top+.65,y)*smoothstep(0.,1.,10.-y);
	if(top>1.) intensity *= canopy;
}
void fragment() {
	ALBEDO = vec3(.53,.76,1.);
	ALPHA = intensity * (1.-abs(UV.x*2.-1.)) * UV.y;
}
