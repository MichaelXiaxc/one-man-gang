shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float clock_time;
varying vec2 q;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	q=vec2(p.x+p.z,p.y);
}
float hash(vec2 a){
	vec3 k=fract(a.xyx*vec3(.1195,.1815,.1321));
	k+=dot(k,k.zxy+19.19);
	return fract((k.x+k.y)*k.z);
}
void fragment(){
	float t=clock_time;
	vec3 base=mix(vec3(.014,.009,.041),vec3(.047,.056,.193),UV.y);
	float wave=.5+.5*sin(q.x*1.384+q.y*.973+t*.193+.688*cos(q.x*.881+t*.223));
	base+=vec3(.038,.121,.127)*pow(wave,4.)*smoothstep(.116,.883,UV.y);
	for(int i=0;i<2;i++){
		float k=float(i);
		vec2 cell=q*(2.109+k*1.719)+.482;
		float a=hash(floor(cell));
		float b=hash(floor(cell+181.6));
		vec2 d=fract(cell)-vec2(.137+.726*a,.288+.363*b);
		float star=1.-smoothstep(.017,.065+.05*a,length(d));
		float ray=.042/(.081+abs(d.x*d.y)*713.)*(1.-smoothstep(.0,.219,length(d)));
		base+=mix(vec3(.343,.478,.737),vec3(.791,.463,.159),b)*(star+ray)*step(.596,b)*(.677+.239*sin(t*2.133+a*29.172));
	}
	if(OUTPUT_IS_SRGB)base=pow(base,vec3(.673));
	ALBEDO=base;
}

