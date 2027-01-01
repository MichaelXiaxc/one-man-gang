shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, skip_vertex_transform;
uniform float clock_time;
uniform float shift;
varying float power;
void vertex(){
	float t=clock_time+shift;
	vec4 s=INSTANCE_CUSTOM;
	float a=fract(t*(1.43+.677*s.y)+s.x);
	float burst=smoothstep(.016,.309,sin(t*2.682)+.17*sin(t*6.18));
	vec3 v=vec3((s.y-.5)*1.936,.477+.763*s.z,(s.w-.5)*.957);
	vec3 p=MODEL_MATRIX[3].xyz+v*a-vec3(.0,2.731*a*a,0.);
	vec2 dir=(VIEW_MATRIX*vec4(v-vec3(.0,5.462*a,0.),.0)).xy;
	dir=normalize(dir+vec2(.0001));
	vec2 streak=dir*(.052+a*.136)*VERTEX.y+vec2(-dir.y,dir.x)*VERTEX.x*.024;
	VERTEX=(VIEW_MATRIX*vec4(p,1.)).xyz+vec3(streak,0.);
	power=(1.-a)*burst;
}
void fragment(){
	float alpha=1.-smoothstep(.45,1.,length(UV*2.-1.));
	ALBEDO=mix(vec3(2.45,.477,.027),vec3(2.17,2.93,3.96),power*power);
	ALPHA=alpha*power;
}

