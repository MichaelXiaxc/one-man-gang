shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, skip_vertex_transform;

uniform int kind;
uniform float rise;
uniform float clock_time;
varying vec3 seed;
varying float age;

void vertex() {
	seed=INSTANCE_CUSTOM.rgb;
	float speed=mix(.76,1.31,seed.y);
	float rate=kind==0?.22:(kind==3?.91:(kind==4?.076:.17));
	age=fract(seed.x+clock_time*speed*rate);
	float a=6.28318*(age+seed.z);
	float size=INSTANCE_CUSTOM.a;
	vec3 pos=MODEL_MATRIX[3].xyz;
	vec2 shape=VERTEX.xy;
	if(kind==0){
		pos+=vec3(.22*sin(a)+.41*age,rise*age,.25*cos(a));
		size*=.59+age*.58;
	}else if(kind==3){
		pos+=vec3(1.63*(seed.y-.5)*age,rise*3.9*age*(1.-age),2.07*(seed.z-.5)*age);
		shape.y*=1.61;
	}else{
		pos+=vec3((.71+seed.y)*age+.26*sin(a),-rise*age,.22*cos(a+seed.z));
		if(kind==1){
			float spin=a*(1.3+seed.z);
			shape=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*shape;
			shape.y*=.96+.45*sin(a*3.);
		}
	}
	VERTEX=(VIEW_MATRIX*vec4(pos,1.)).xyz+vec3(size*shape,0.);
}

void fragment() {
	vec2 q=UV*2.-1.;
	float fall=smoothstep(0.,.112,age)*(1.-smoothstep(.82,1.,age));
	float r=length(q);
	float fade=1.-smoothstep(.79,1.,r);
	vec3 tint=vec3(.52,.81,1.);
	if(kind==0){
		float rim=smoothstep(.58,.936,r);
		float fleck=1.-smoothstep(.114,.204,length(q+vec2(.42,.51)));
		float window=(1.-smoothstep(.011,.075,abs(.76-r)))*smoothstep(.0,.62,q.x);
		tint+=vec3(.47,.11,.097)*sin(4.*q.y+seed.x*6.283);
		tint+=vec3(1.85,1.96,1.77)*fleck+.83*window;
		fade=(.107+rim*.715+.74*fleck+window*.55)*(1.-smoothstep(.927,1.,r));
	}else if(kind==1){
		tint=mix(vec3(.92,.085,.124),vec3(1.,.72,.53),seed.z);
		fade*=1.-smoothstep(.494,.827,abs(q.y+.22*q.x*q.x));
	}else if(kind==2){
		tint=vec3(.66,.88,1.15);
		fade*=.66;
	}else if(kind==3){
		tint=vec3(.585,.917,1.36);
		fade*=.64;
	}else{
		tint=vec3(1.71,.86,.22);
		fade*=.27+.46*sin(age*3.14);
	}
	ALBEDO=tint;
	ALPHA=clamp(fade*fall,0.,1.);
}

