shader_type spatial;
render_mode unshaded,world_vertex_coords;

uniform float clock_time;
varying vec3 tint;

void vertex(){
	vec3 origin=MODEL_MATRIX[3].xyz;
	float seed=fract(dot(origin,vec3(4.746,.653,8.241)));
	float t=fract(clock_time*(.357+.539*seed)+seed*13.6);
	float amount=smoothstep(.0,.12,t)*(1.-smoothstep(.52,1.,t));
	vec3 drift=vec3(.267*t+.166*sin(t*5.2+seed*21.7),1.3*t+.377*t*t,.08*cos(seed+t*5.));
	VERTEX=(VERTEX-origin)*amount+origin+drift;
	tint=INSTANCE_CUSTOM.rgb*(2.82+1.327*sin(seed*4.+clock_time*6.3));
}
void fragment(){
	ALBEDO=tint;
}

