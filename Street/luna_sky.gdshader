shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float clock_time;
uniform bool finale=false;

float hash(vec2 q){
	vec3 h=fract(q.xyx*vec3(.1063,.1347,.1417));
	h+=dot(h,h.zxy+17.463);
	return fract((h.x+h.y)*h.z);
}

vec3 sparks(vec2 q,float t,vec3 hue){
	float f=fract(t);
	float r=length(q);
	float a=atan(q.y,q.x)+t*.133;
	float petal=abs(sin(a*9.));
	float reach=(1.-pow(1.-f,3.))*.907;
	float spark=(1.-smoothstep(.023,.069,abs(r-reach)))*(1.-smoothstep(.04,.241,petal));
	float veil=(1.-smoothstep(.0,.28,abs(r-reach+.09)))*(1.-smoothstep(.038,.117,petal*r));
	return hue*(spark+.44*veil)*(1.-smoothstep(.32,.954,f))*smoothstep(.0,.18,f);
}

void fragment(){
	vec2 p=(UV-.5)*vec2(11.693,-2.621);
	float r=length(p);
	float t=clock_time;
	vec3 sky=mix(vec3(.074,.012,.116),vec3(.003,.013,.057),smoothstep(-1.617,1.834,p.y));
	sky+=vec3(.742,.211,.035)*exp(-abs(r-1.162)*2.473)*(.861+.137*cos(t*2.));
	// Distant paper lanterns rise between the roof lines.
	for(int k=0;k<2;k++){
		float depth=float(k);
		vec2 uv=p*vec2(1.763,1.123)*(1.+.514*depth);
		uv+=vec2(.104*cos(t*.713+p.y+depth),-t*(.183+depth*.085));
		float seed=hash(floor(uv));
		vec2 local=fract(uv)-.5;
		local.x+=.233*cos(78.71*seed);
		local.y+=.241*sin(51.11*seed);
		float core=max(abs(local.x)-.076-local.y*.173,abs(local.y)-.089);
		float wick=1.-smoothstep(-.013,.019,core);
		float warmth=.743+.226*cos(t*4.67+seed*179.);
		float halo=exp(-length(local)*8.31);
		sky+=vec3(1.632,.596,.114)*(wick+.372*halo)*step(.478,seed)*warmth*(1.-.611*depth);
	}
	float star=hash(floor(p*vec2(6.,7.)));
	float grain=length(fract(p*vec2(6.,7.))-.5);
	sky+=vec3(.821,.751,.632)*(1.-smoothstep(.0,.144,grain))*step(.941,star)*(.684+.317*cos(t*2.+14.*star));
	if(finale){
		sky+=sparks(p-vec2(-3.752,.543),t*.681,vec3(2.73,.741,.149));
		sky+=sparks(p-vec2(3.276,.417),t*.613+.433,vec3(1.354,.976,.24));
		sky+=sparks((p-vec2(4.249,-.147))*1.251,t*.737+.769,vec3(2.158,.318,.227));
	}
	ALBEDO=OUTPUT_IS_SRGB?pow(sky,vec3(.722)):sky;
}
