shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform float clock_time;
varying float seed;
varying float ear;
void vertex(){
	float t=clock_time;
	vec3 world=MODEL_MATRIX[3].xyz;
	seed=INSTANCE_CUSTOM.r;
	ear=UV.x;
	float sway=sin(t*1.847+world.x*.916-world.z*1.724);
	float ripple=sin(t*3.254+world.z*2.573+seed);
	float tip=VERTEX.y;
	VERTEX.x+=tip*tip*(.161+.154*sway+.042*ripple);
	VERTEX.z+=tip*tip*(.037+.062*ripple);
	NORMAL=normalize(vec3(NORMAL.x+.109*sway,.647,NORMAL.z+.471));
}
void fragment(){
	vec3 stem=mix(vec3(.129,.207,.021),vec3(.483,.502,.074),seed);
	vec3 head=mix(vec3(.698,.324,.023),vec3(.897,.646,.117),seed);
	vec3 base=mix(stem,head,ear);
	if(OUTPUT_IS_SRGB)base=pow(base,vec3(.651));
	ALBEDO=base;
	EMISSION=.142*base;
	ROUGHNESS=.96;
}

