shader_type spatial;
render_mode unshaded;

uniform int chapter;
uniform float clock_time;
varying vec2 water;
void vertex(){water=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}

float seed(vec2 p){
	vec3 a=fract(p.xyx*vec3(.1271,.1175,.1346));
	a+=dot(a,a.zxy+17.893);
	return fract((a.x+a.y)*a.z);
}
float n(vec2 p){
	vec2 a=floor(p);
	vec2 b=smoothstep(vec2(.0),vec2(1.),fract(p));
	return mix(mix(seed(a),seed(a+vec2(1,0)),b.x),mix(seed(a+vec2(0,1)),seed(a+1.),b.x),b.y);
}
float halo(vec2 p,vec2 size){
	vec2 q=p/size;
	return 1./(1.+dot(q,q)*2.);
}
float border(vec2 p,vec2 size){
	vec2 d=abs(p)-size;
	return max(d.x,d.y);
}
float stripe(float f,float w){return 1.-smoothstep(.0,w,abs(f));}

vec3 bisque(vec2 p,float time){
	float pot=border(p-vec2(-2.175,-2.405),vec2(7.425,2.825));
	if(pot>.04)return vec3(.061,.013,.044);
	float swell=n(p*1.29+vec2(-time*.117,.0));
	vec2 q=p+vec2(.131*sin(p.y*1.104+time),swell*.125);
	float film=n(q*vec2(2.14,3.113)+vec2(.128,.093)*time);
	float oil=n(q*vec2(1.328,2.576)+vec2(-.081,.044)*time);
	vec3 tea=mix(vec3(.312,.058,.012),vec3(.674,.17,.027),swell*.57+oil*.43);
	tea+=vec3(.171,.086,.012)*smoothstep(.411,.687,film);
	tea+=vec3(.227,.125,.028)*stripe(oil-.58,.049);
	tea+=vec3(.337,.139,.022)*stripe(pot+.136,.209);
	vec2 cell=q*1.86;
	float key=seed(floor(cell));
	float age=fract(time*(.281+.682*key)+key*13.7);
	vec2 v=fract(cell)-.5;
	float r=length(v)-age*(.126+.198*key);
	float pop=stripe(r,.079)*smoothstep(.0,.19,age)*(1.-smoothstep(.581,.997,age));
	tea+=vec3(.72,.466,.143)*pop*step(.413,key);
	tea*=.61+.39*smoothstep(.0,.391,-pot);
	float a=border(p-vec2(-3.72,-3.975),vec2(2.68,1.255));
	float b=border(p-vec2(2.5,-3.65),vec2(1.38,.93));
	tea*=.471+.529*smoothstep(.0,.543,min(a,b));
	tea*=.47+.53*smoothstep(.56,1.,length(p-vec2(-7.5,-3.73)));
	return tea;
}

vec3 pier(vec2 p,float time,bool winter){
	vec2 q=p*vec2(.973,2.643);
	float swell=n(q*.661+vec2(.247,-.139)*time);
	float catch_light=n(q*vec2(2.481,4.141)+vec2(-.637,.21)*time+swell);
	vec2 u=p+vec2(.256*(swell-.5),.16*(catch_light-.5));
	float sparkle=smoothstep(.741,.968,catch_light);
	float foam=pow(.5+.5*sin(u.y*15.+u.x*.49+swell*14.+time*.748),18.);
	vec3 sea;
	if(winter){
		float sill=-border(p-vec2(.35,.0),vec2(8.35,2.12));
		sea=mix(vec3(.019,.047,.177),vec3(.036,.235,.387),swell);
		sea+=vec3(.116,.356,.501)*(foam*.231+sparkle*.721);
		float glint=halo(u-vec2(-1.108,-1.87),vec2(.987,2.351));
		glint+=halo(u-vec2(5.327,2.01),vec2(1.072,2.47));
		sea+=vec3(.886,.333,.073)*glint*(.39+.51*catch_light+.61*sparkle);
		sea*=.55+.45*smoothstep(.0,.497,abs(sill));
		float slush=n(u*vec2(8.773,11.364)+swell*.411);
		sea+=vec3(.21,.444,.568)*exp(-abs(sill)*5.1)*smoothstep(.241,.68,slush);
		sea*=mix(.93,.713,smoothstep(-.18,.23,sill));
	}else{
		float sill=5.25-length(p-vec2(.0,-.4));
		sea=mix(vec3(.011,.082,.104),vec3(.044,.298,.318),swell);
		sea+=vec3(.136,.388,.352)*(.235*foam+.557*sparkle);
		vec3 glow=vec3(.812,.351,.055);
		float pier_light=halo(u-vec2(.0,-5.53),vec2(.611,1.721));
		pier_light+=halo(u-vec2(4.912,-.735),vec2(.521,1.217));
		pier_light+=halo(u-vec2(-4.915,-.73),vec2(.527,1.411));
		sea+=glow*(.294+.318*catch_light+.637*sparkle)*pier_light;
		sea*=.564+.436*smoothstep(.0,.361,abs(sill));
	}
	return sea;
}
void fragment(){
	vec3 tint=vec3(.018,.014,.038);
	if(chapter==49)tint=bisque(water,clock_time);
	if(chapter==50||chapter==55)tint=pier(water,clock_time,chapter==55);
	if(chapter==51)tint=vec3(.014,.049,.065);
	if(chapter==52)tint=vec3(.009,.004,.027);
	if(chapter==53)tint=vec3(.012,.034,.039);
	if(chapter==54)tint=vec3(.071,.025,.041);
	if(chapter==56)tint=vec3(.041,.007,.029);
	ALBEDO=OUTPUT_IS_SRGB?pow(tint,vec3(.739)):tint;
}

