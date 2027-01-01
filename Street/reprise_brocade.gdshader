shader_type spatial;
render_mode cull_disabled;

// Each panel is fixed along its short upstream edge. A travelling wave
// narrows the hem as it curls. The woven pattern moves with the cloth.
uniform float clock_time;
uniform float ovation = -1.;
varying vec3 dye;
varying float spread;
varying float glint;

float wave(vec2 uv,float phase){
	float t=clock_time;
	return sin(uv.x*17.48+t*1.56+phase+uv.y*2.13)*.32
		+.43*sin(uv.x*6.19-t*1.991+phase+uv.y*5.17)
		+.23*sin(uv.x*27.8+t*.877+uv.y*1.32);
}
void vertex(){
	vec3 center=MODEL_MATRIX[3].xyz;
	float phase=.576*center.x+1.737*center.z;
	float gust=smoothstep(.0,.37,ovation);
	float v=UV.y;
	float w=wave(UV,phase);
	float curl=v*(.145+.109*gust);
	float flap=v*v*.038*sin(phase+v*4.2+clock_time*1.526);
	VERTEX=vec3(UV.x-.5+flap,-.071*v+w*curl,v-.081*v*v*w*w);
	vec2 delta=vec2(wave(UV+vec2(.006,0.),phase)-w,wave(UV+vec2(0.,.006),phase)-w);
	NORMAL=normalize(vec3(-delta.x*curl,.006,.00042-delta.y*curl));
	dye=INSTANCE_CUSTOM.rgb;
	spread=1.+.154*w;
	glint=.5+.5*sin(phase+UV.x*9.412+UV.y*4.681+clock_time*1.227);
}
float edge(float f){
	float a=max(.002,.583*fwidth(f));
	return 1.-smoothstep(-a,a,f);
}
float thread(float f,float radius){return edge(abs(f)-radius);}
void fragment(){
	vec2 p=UV-.5;
	vec2 q=p*vec2(1.72,1.);
	float seam=max(abs(p.x)*1.636-.741,abs(p.y)-.437);
	float rim=max(thread(seam,.011),thread(seam+.047,.006));
	float radial=length(q);
	float petal=.5+.5*cos(8.*atan(q.y,q.x+.00001));
	float flower=edge(radial-.214-.11*petal);
	flower*=1.-edge(radial-.162-.097*petal);
	flower+=edge(radial-.122)-edge(radial-.094)+edge(radial-.048);
	// Curling threads fan out towards the neighbouring strip.
	vec2 knot=vec2(abs(q.x)-.498,abs(q.y)-.145);
	float swirl=thread(length(knot)-.121,.019);
	swirl*=smoothstep(.14,.318,radial);
	float bar=thread(abs(q.y)-.047,.012)*smoothstep(.231,.351,abs(q.x))*edge(abs(q.x)-.638);
	float shimmer=.957+.043*sin(385.3*UV.y);
	vec3 silk=dye*spread*(.976+.163*glint);
	silk*=1.-.351*step(.0,seam);
	vec3 gold=mix(vec3(.713,.248,.026),vec3(.984,.681,.153),glint);
	vec3 c=mix(silk,gold,clamp(max(rim,flower+swirl+bar),.0,1.))*shimmer;
	ALBEDO=OUTPUT_IS_SRGB?pow(c,vec3(.702)):c;
	ROUGHNESS=.42;
	SPECULAR=.279;
}

