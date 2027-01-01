shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, skip_vertex_transform;
uniform float clock_time;
varying float glow;
void vertex(){
	vec3 seed=INSTANCE_CUSTOM.rgb;
	float age=clock_time*(.46+.74*seed.y)+6.28*seed.x;
	float flash=sin(age+seed.z*13.46);
	glow=smoothstep(-.42,.69,flash)*(.61+.39*seed.y);
	vec3 p=MODEL_MATRIX[3].xyz;
	p+=vec3(.296*sin(age*1.364),.24*cos(age*.996),.297*sin(age*.81+seed.z*2.31));
	VERTEX=(VIEW_MATRIX*vec4(p,1.)).xyz+vec3(VERTEX.xy*INSTANCE_CUSTOM.a,.0);
}
void fragment(){
	float d=length(UV*2.-1.);
	float spark=1.-smoothstep(.046,.291,d);
	float bloom=pow(max(.0,1.-d),2.56);
	ALBEDO=mix(vec3(1.116,.533,.044),vec3(1.3,1.34,.56),spark);
	ALPHA=(spark+.396*bloom)*glow;
}

