shader_type spatial;
render_mode diffuse_burley;

float hash(vec2 p){
	vec3 v=fract(p.xyx*vec3(.1293,.1871,.1334));
	v+=dot(v,v.yzx+7.735);
	return fract((v.x+v.y)*v.z);
}
float band(float d,float w){
	float aa=max(.003,fwidth(d)*.614);
	return 1.-smoothstep(-aa,aa,abs(d)-w);
}

void fragment(){
	vec2 tiles=UV*vec2(16.,5.);
	tiles.x+=.5*mod(floor(tiles.y),2.);
	float h=hash(floor(tiles));
	vec2 uv=.5-abs(fract(tiles)-.5);
	float seam=min(uv.x,uv.y);
	float z=UV.y;
	vec3 brick=mix(vec3(.326,.026,.027),vec3(.581,.077,.029),h);
	vec3 blue=mix(vec3(.011,.023,.057),vec3(.019,.181,.201),h);
	float sash=max(band(z-.17,.169),band(z-2.031,.384));
	float edge=max(band(z-1.622,.051),band(z-2.457,.043));
	vec3 tint=mix(brick,blue,sash);
	tint*=.471+.529*smoothstep(.0,.071,seam);
	vec2 curl=vec2(fract(UV.x*8.)-.5,z-1.847);
	float motif=max(band(length(curl)-.388,.021),band(length(curl)-.284,.013));
	float gold=max(edge,motif*band(z-2.031,.386));
	tint=mix(tint,vec3(.687,.287,.041),gold);
	tint*=.617+.382*smoothstep(.0,.432,z);
	tint*=1.-.419*smoothstep(2.733,3.269,z);
	ALBEDO=OUTPUT_IS_SRGB?pow(tint,vec3(.691)):tint;
	ROUGHNESS=.714-.27*sash-.2*gold;
	SPECULAR=.361;
}
