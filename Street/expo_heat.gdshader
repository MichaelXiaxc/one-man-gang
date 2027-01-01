shader_type spatial;
render_mode unshaded;

// Flame inside a recessed arched firebox. The brick arch, grate, split logs
// and sparks in front are three-dimensional and independent of the fire.
uniform float clock_time;
varying vec2 panel;

void vertex(){
	panel=VERTEX.xy;
}

float hash(vec2 a){
	vec3 k=fract(a.xyx*vec3(.1295,.1715,.1321));
	k+=dot(k,k.zxy+19.19);
	return fract((k.x+k.y)*k.z);
}
float noise2(vec2 a){
	vec2 b=floor(a);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(a));
	return mix(mix(hash(b),hash(b+vec2(1.,0.)),f.x),
		mix(hash(b+vec2(0.,1.)),hash(b+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec2 p=vec2(panel.x*2.,panel.y+.5);
	float arch=length(vec2(p.x,max(0.,p.y-.39)*1.65));
	if(arch>.998) discard;
	float t=clock_time;
	vec2 q=p*vec2(4.1,2.7);
	q.x+=.127*sin(p.y*5.+t*2.7);
	float wind=noise2(q+vec2(.57,-2.11*t));
	float fold=noise2(q*vec2(1.92,1.3)+vec2(wind,-2.74*t));
	float spark=noise2(q*3.6+vec2(1.146*wind,-4.51*t));
	float shape=.42-.27*p.y-.49*arch+.43*wind+.217*fold+.08*spark;
	float tongues=.233*abs(sin(p.x*8.7+wind*1.7+p.y*.71));
	float f=shape+tongues*(1.-p.y)-.14*p.y;
	vec3 c=mix(vec3(.081,.009,.004),vec3(1.34,.068,.003),smoothstep(.041,.49,f));
	c=mix(c,vec3(2.86,.56,.024),smoothstep(.465,.57,f));
	c=mix(c,vec3(4.47,1.76,.213),smoothstep(.634,.746,f));
	c+=vec3(.36,.034,.001)*smoothstep(.74,.971,arch);
	ALBEDO=c;
}

