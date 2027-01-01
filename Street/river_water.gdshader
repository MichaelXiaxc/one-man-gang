shader_type spatial;
render_mode diffuse_burley;
uniform bool polar;
uniform float clock_time;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}

float hash(vec2 a){
	vec3 k=fract(a.xyx*vec3(.1195,.1815,.1321));
	k+=dot(k,k.zxy+19.19);
	return fract((k.x+k.y)*k.z);
}
float noise2(vec2 a){
	vec2 b=floor(a);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(a));
	return mix(mix(hash(b),hash(b+vec2(1.,0.)),f.x),mix(hash(b+vec2(0.,1.)),hash(b+vec2(1.)),f.x),f.y);
}
float box(vec2 a,vec2 size){
	vec2 d=abs(a)-size;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.);
}
float fish(vec2 q,float t){
	q.y+=.047*sin(t+q.x*6.)*q.x;
	float body=length(q*vec2(2.29,6.4))-.938;
	float tail=max(abs(q.x-.46)-.124,abs(q.y)-.054-(q.x-.36)*.59);
	float fin=max(abs(q.x+.074)-.089,abs(q.y)-.14-.339*(q.x+.126));
	return 1.-smoothstep(-.055,.033,min(body,min(tail,fin)));
}
void fragment(){
	float t=clock_time;
	vec2 drift=p+vec2(t*(polar?.37:.15),.043*sin(p.x+t));
	float ripple=noise2(drift*vec2(1.82,9.34)+vec2(.0,t*.51));
	float swell=noise2(drift*vec2(.36,1.24));
	float depth=noise2(drift*.45+1.69);
	float band=smoothstep(.44,.83,swell);
	vec3 deep=polar?vec3(.004,.026,.073):vec3(.009,.161,.196);
	vec3 shallow=polar?vec3(.026,.223,.298):vec3(.093,.618,.548);
	vec3 base=mix(deep,shallow,.087+.372*depth+.193*swell);
	float caustic=sin(5.521*drift.x+sin(3.712*p.y+t*.834))+sin(5.922*drift.y+.598*cos(5.38*p.x-t*.717));
	base+=vec3(.012,.038,.043)*pow(1.-abs(.5*caustic),8.)*(polar?.566:.98);
	float edge=polar ? -box(p-vec2(.5,-.375),vec2(8.5,4.825)) :
		max(-box(p-vec2(.65,-6.35),vec2(6.25,3.65)),-box(p-vec2(1.3,2.275),vec2(5.6,1.275)));
	vec2 outwards=abs(p-vec2(-.05,.345))-vec2(12.6,7.775);
	edge=max(edge,max(outwards.x,outwards.y));
	if(!polar && p.y< -6.9 && abs(p.x-.65)<6.25)edge=6.25-abs(p.x-.65);
	float shore=1.-smoothstep(.0,polar?.94:1.25,edge);
	base=mix(base,shallow,shore*.743);
	for(int i=0;i<3;i++){
		// Schools have different depths, speeds and headings. Refraction is
		// strongest on the deepest one, swimming against the main current.
		float k=float(i);
		vec2 swim=p+vec2(t*(.341+.143*k),.116*sin(t*.771+1.04*p.x+k*2.173));
		if(i==0)swim.x=-p.x+t*.233;
		vec2 grid=swim*vec2(.097,.161)+vec2(.276*k-.147,.322*k);
		float id=hash(floor(grid)+k*91.21);
		vec2 dart=vec2(.022*ripple,.081*sin(t*1.114+id*16.1));
		vec2 q=(fract(grid)-.5)*vec2(10.309,6.211)+dart+vec2(id*2.44,1.864*(id-.5));
		q.y+=q.x*(.119*sin(t*1.32+id*4.113)+.19*(id-.5));
		float silhouette=fish(q/(.67+id*.577),t*6.82+id*11.+k*1.31);
		base=mix(base,polar?deep*.38:vec3(.027,.128,.142),silhouette*(.391+.201*k));
	}
	vec2 bub=drift*vec2(1.27,.903)+.144*vec2(0,t);
	float bubble=hash(floor(bub));
	float phase=fract(t*.41+bubble*16.109);
	float radius=length((fract(bub)-.5)*vec2(1.,1.34));
	float bead=step(.667,bubble)*(1.-smoothstep(.003,.024,abs(radius-.105*phase)));
	base+=vec3(.124,.251,.31)*bead*sin(phase*3.1416);
	float luster=ripple*.7+.3*swell;
	float crest=smoothstep(.725,.867,luster);
	float foam=1.-smoothstep(.042,.213,edge-(ripple*.117+.042*sin(t*2.2+p.x*2.71)));
	base+=mix(vec3(.035,.107,.128),vec3(.224,.397,.413),band)*crest*(polar?.781:1.);
	base=mix(base,vec3(.428,.767,.838),foam*(.37+.43*ripple));
	base*=.72+.28*smoothstep(-.075,.35,edge);
	if(polar){
		base*=.617+.383*(1.-smoothstep(.01,1.44,max(outwards.x,outwards.y)));
		base+=vec3(.001,.018,.014)*sin(p.y*1.811+2.96*depth+t*.31);
		base+=vec3(.31,.136,.021)*exp(-length((p-vec2(11.64,9.161))*vec2(1.16,.94))*1.61)*ripple;
	}
	if(OUTPUT_IS_SRGB)base=pow(max(vec3(0.),base),vec3(.68));
	ALBEDO=base;
	EMISSION=base*(polar?.32:.245)+vec3(.35,.52,.69)*smoothstep(.852,.906,luster);
	ROUGHNESS=.427;
	SPECULAR=.23;
}

