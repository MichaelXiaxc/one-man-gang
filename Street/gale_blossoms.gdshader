shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float clock_time;
varying vec3 paint;
varying float petal;
varying float tip;
void vertex(){
	vec4 seed=INSTANCE_CUSTOM;
	vec3 pos=MODEL_MATRIX[3].xyz;
	petal=UV.x;
	tip=UV.y;
	vec3 stem=mix(vec3(.026,.147,.04),vec3(.167,.415,.047),tip);
	vec3 head=mix(seed.rgb*.547,seed.rgb,smoothstep(.04,.94,tip));
	head+=vec3(.15,.088,.026)*pow(tip,4.);
	paint=mix(stem,head,petal);
	float wave=sin(.89*pos.x+.514*pos.z+clock_time*2.74)+.34*sin(4.176*clock_time+seed.w*12.431);
	VERTEX.x+=wave*.052*VERTEX.y*VERTEX.y;
	VERTEX.z+=.024*sin(pos.x+clock_time*1.698)*VERTEX.y;
}
void fragment(){
	vec3 tint=OUTPUT_IS_SRGB?pow(paint,vec3(.74)):paint;
	if(!FRONT_FACING)NORMAL=-NORMAL;
	ALBEDO=tint;
	EMISSION=tint*(.12+.152*petal+.09*tip);
	ROUGHNESS=.58;
	SPECULAR=.177;
}
