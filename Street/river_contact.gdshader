shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float clock_time;
uniform float exposure;
float rect(vec2 p,vec2 size){
	vec2 d=abs(p)-size;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.);
}
float seg(vec2 p,vec2 a,vec2 b){
	vec2 v=p-a;
	vec2 d=b-a;
	return length(v-d*clamp(dot(v,d)/max(.0001,dot(d,d)),0.,1.));
}
float disk(vec2 p,float radius){return length(p)-radius;}
float mask(float d){return 1.-smoothstep(-.009,.011,d);}
float dog(vec2 q,float a){
	float f=sin(a);
	float s=cos(a);
	q.y-=.097*f;
	vec2 hip=vec2(.184,.032+.051*s);
	vec2 shoulder=vec2(-.146,.037-.024*s);
	vec2 head=vec2(-.264,.163+.037*f);
	vec2 ear=head+vec2(.126,.017+.058*s);
	vec2 tail=hip+vec2(.19,.083+.088*s);
	float d=seg(q,hip,shoulder)-.088;
	d=min(d,seg(q,shoulder,head)-.071);
	d=min(d,disk(q-head,.096));
	d=min(d,seg(q,head,head+vec2(-.124,-.019))-.047);
	d=min(d,seg(q,head+vec2(.021,.024),ear)-.045);
	d=min(d,seg(q,hip,tail)-.026);
	d=min(d,seg(q,tail,tail+vec2(.052,.074))-.022);
	for(int i=0;i<2;i++){
		float e=a+float(i)*1.17;
		vec2 knee=hip+vec2(-.036+.076*sin(e),-.121+.045*cos(e));
		vec2 foot=knee+vec2(.129*sin(e),-.094+.058*sin(e));
		d=min(d,seg(q,hip,knee)-.043);
		d=min(d,seg(q,knee,foot)-.027);
		d=min(d,seg(q,foot,foot-vec2(.042,0.))-.027);
		vec2 elbow=shoulder+vec2(-.007-.123*sin(e),-.109+.047*sin(e));
		vec2 paw=elbow+vec2(-.059*sin(e),-.081+.062*cos(e));
		d=min(d,seg(q,shoulder,elbow)-.033);
		d=min(d,seg(q,elbow,paw)-.026);
		d=min(d,seg(q,paw,paw-vec2(.041,.002))-.027);
	}
	d=max(d,-disk(q-head+vec2(.032,-.019),.019));
	return d;
}
void fragment(){
	vec2 q=UV-.5;
	float run=clock_time*1.773*(1.-step(1.,exposure));
	float u=UV.x*5.+run;
	float frame=floor(u);
	vec2 cell=vec2(fract(u)-.5,-q.y);
	vec3 black=vec3(.014,.021,.029);
	vec3 white=mix(vec3(.719,.463,.172),vec3(1.19,.946,.682),step(UV.x,exposure));
	vec3 paper=mix(black,white,mask(rect(cell,vec2(.478,.372))));
	float perforation=mask(rect(vec2(fract(8.*cell.x)-.5,abs(cell.y)-.438),vec2(.279,.034)));
	paper=mix(paper,vec3(.671,.792,.823),perforation);
	float silhouette=mask(dog(cell*vec2(1.057,1.16),frame*1.394+.692));
	paper=mix(paper,black,silhouette*mask(abs(cell.y)-.372));
	if(exposure>=1.)paper*=1.032+.083*sin(clock_time*6.7);
	ALBEDO=paper;
}

