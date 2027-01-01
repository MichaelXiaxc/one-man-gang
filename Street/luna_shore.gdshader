shader_type spatial;
render_mode unshaded;
uniform int chapter;
uniform float clock_time;
uniform vec3 paper_reflex=vec3(0.);
uniform vec3 fin_light=vec3(0.);
uniform vec2 moon_pos=vec2(.0,-3.34);
varying vec2 water;
void vertex(){water=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float hash(vec2 q){
	vec3 h=fract(q.xyx*vec3(.1043,.1821,.1627));
	h+=dot(h,h.zyx+16.384);
	return fract((h.x+h.z)*h.y);
}
float noise2(vec2 p){
	vec2 a=floor(p);
	vec2 b=smoothstep(vec2(.0),vec2(1.),fract(p));
	return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+vec2(1.)),b.x),b.y);
}
float wash(vec2 p,vec2 span){
	vec2 u=p/span;
	return 1./(1.+dot(u,u)*1.86);
}
vec3 river(vec2 p,bool autumn){
	float t=clock_time;
	vec2 current=vec2(.246*t,-.06*t);
	float swell=noise2((p+current)*vec2(.56,1.94));
	float small=noise2((p+current+vec2(.0,.046*t))*vec2(1.17,8.89)+swell*1.398);
	float crest=noise2((p+current)*vec2(1.92,23.86)+small*1.447);
	float a=.641*swell+.237*small+.122*crest;
	vec3 deep=autumn?vec3(.009,.019,.078):vec3(.007,.026,.102);
	vec3 shallow=autumn?vec3(.027,.196,.251):vec3(.007,.143,.173);
	vec3 moon=autumn?vec3(1.13,.674,.222):vec3(.513,.827,1.361);
	float shift=noise2((p+current)*.32);
	vec3 tint=mix(deep,shallow,.327*a+.757*shift);
	tint+=vec3(.024,.061,.092)*smoothstep(.763,.966,small);
	vec2 fleck=p*vec2(1.07,4.87);
	float twinkle=step(.958,hash(floor(fleck)))*smoothstep(.616,.819,crest);
	twinkle*=1.-smoothstep(.117,.423,length(fract(fleck)-.5));
	tint+=twinkle*vec3(.222,.343,.411);
	float bank=autumn?-5.3:-5.31;
	float warp=.058*sin(14.51*p.y-t*2.09)+.279*(a-.5)+.104*(crest-.5);
	vec2 z=p+vec2(warp,.124*(small-.5));
	float strength=smoothstep(.13,.7,a);
	for(int i=0;i<4;i++){
		float x=float(i)*(autumn?4.193:4.544)-(autumn?7.769:6.813);
		tint+=vec3(.749,.189,.047)*wash(z-vec2(x,bank),vec2(.44,2.43))*strength;
	}
	vec2 center=autumn?vec2(-1.47,-3.33):moon_pos;
	vec2 disk=(z-center)/(autumn?vec2(2.32,1.913):vec2(1.276,1.421));
	disk.y+=.12*(swell-.5);
	float r=length(disk);
	float cut=sqrt(max(.0,1.-disk.y*disk.y));
	float visible=autumn?1.:smoothstep(-.026,.048,disk.x-.683*cut+.16*disk.y);
	float reflection=(1.-smoothstep(.967,1.024,r))*visible;
	float ripple=.547+.332*small+.14*crest;
	tint+=moon*reflection*ripple*(autumn?.68:.86);
	tint+=moon*wash(disk,vec2(1.547,1.174))*.126;
	tint+=moon*wash(z-center-vec2(.0,1.704),vec2(1.979,5.242))*smoothstep(.711,.959,small)*.317;
	if(!autumn){
		vec2 k=z-paper_reflex.xy;
		vec2 f=z-fin_light.xy;
		float flame=wash(k,vec2(.64,1.17))*(.38+.716*strength);
		float oil=wash(k+vec2(0.,.044),vec2(.339,.522))*(.77+crest*.427);
		tint+=paper_reflex.z*(vec3(1.,.161,.02)*flame+vec3(1.,.661,.11)*oil);
		tint+=fin_light.z*vec3(.0,.441,.925)*wash(f,vec2(.747,.743))*(.382+.692*strength);
	}
	if(autumn){
		// Short broken light trails below the lamps on the two outer
		// banks. The moving parts of the moon lamp keep the open water.
		vec2 outside=abs(z-vec2(-.05,.345));
		float rail=min(abs(outside.x-13.413),abs(outside.y-8.894));
		float column=outside.x>12.55?z.y:z.x;
		vec2 glow=vec2(fract(column*.477)-.5,rail*.596);
		tint+=vec3(.953,.169,.023)*wash(glow,vec2(.183,.412))*(.271+.729*strength);
		vec2 shimmer=p*vec2(2.26,7.891);
		float glitter=step(.942,hash(floor(shimmer)))*smoothstep(.639,.924,small);
		glitter*=1.-smoothstep(.084,.479,length(fract(shimmer)-.5));
		tint+=moon*glitter*(.935*wash(disk-vec2(.0,1.514),vec2(1.83,1.779))+.143);
		tint+=vec3(.167,.038,.009)*wash(z-vec2(4.146,-5.46),vec2(1.963,1.426));
		// Reflected light narrows by the waterline below both flues.
		float border=min(min(p.x+9.7,6.6-p.x),min(3.4-p.y,p.y+5.3));
		border=min(border,dot(p-vec2(6.6,-1.2),vec2(-.796,-.606)));
		border=min(border,dot(p-vec2(-6.24,3.4),vec2(.761,-.648)));
		tint*=1.-.38*exp(-max(.0,border)*3.764)*step(.0,border);
		tint*=mix(vec3(.754,.831,1.047),vec3(1.057,1.,.982),reflection);
	}
	tint*=1.-.316*wash(p-vec2(-.241,bank),vec2(18.,1.176));
	return tint;
}
void fragment(){
	vec3 tint=vec3(.012,.026,.045);
	if(chapter==41||chapter==48)tint=river(water,chapter==48);
	if(chapter==42){
		float h=noise2((water+vec2(clock_time*.417,.0))*vec2(.35,.683));
		tint=mix(vec3(.038,.247,.394),vec3(.98,.74,.361),smoothstep(.348,.933,h)*.7);
	}
	ALBEDO=OUTPUT_IS_SRGB?pow(tint,vec3(.749)):tint;
}
