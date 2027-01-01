shader_type spatial;
render_mode diffuse_burley;
uniform int chapter;
uniform float clock_time;
varying vec2 q;
void vertex(){q=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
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
float rect(vec2 a,vec2 size){
	vec2 d=abs(a)-size;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.);
}
float ray(vec2 p,float t){
	float v=sin(p.x+1.174*sin(p.y+t))+.875*sin(p.y+1.084*cos(p.x+t*.57));
	return pow(1.-abs(v)*.499,8.);
}
void fragment(){
	float t=clock_time;
	vec2 pos=q+vec2(t*.383,.071*sin(q.x+t));
	float field=noise2(pos*.417);
	float shallow=noise2(q*.99+vec2(t*.081,.142));
	float ripple=noise2(pos*vec2(1.284,7.281)+vec2(.0,.307*t));
	float glint=smoothstep(.724,.869,.766*ripple+.234*field);
	float edge=rect(q-vec2(-.05,.345),vec2(12.6,7.775));
	vec3 glow=vec3(.0);
	vec3 base=vec3(.018,.046,.071)*(.511+.66*field);
	if(chapter==30){
		float channel=-rect(q-vec2(0.,-.525),vec2(9.,4.825));
		channel=min(channel,rect(q-vec2(0.,-.5),vec2(3.6,1.9)));
		float bank=1.-smoothstep(.0,.873,max(channel,edge));
		base=mix(vec3(.012,.206,.302),vec3(.073,.59,.603),.473*field+.251*shallow+.29*bank);
		base+=vec3(.051,.114,.129)*ray((pos+.14*vec2(shallow,field))*vec2(2.617,3.317),t*.497);
		glow+=vec3(.207,.466,.541)*glint;
		float wake=smoothstep(.31,.741,ripple)*exp(-max(channel,edge)*6.);
		glow+=vec3(.22,.376,.513)*wake;
	}else if(chapter==31){
		vec2 pole=q+vec2(0.,.4);
		float d=length(pole);
		float a=atan(pole.x,pole.y+.001);
		float foam=1.-smoothstep(.012,.482,abs(5.25-d));
		base=mix(vec3(.011,.032,.119),vec3(.016,.221,.298),.412*field+.362*shallow+.131*foam);
		base+=vec3(.022,.067,.096)*ray(pole*4.123,t*.697);
		glow+=vec3(.176,.044,.042)*smoothstep(.627,.947,cos(a*12.+.393*ripple))*foam;
		glow+=vec3(.18,.417,.474)*glint;
	}else if(chapter==32){
		float bank=-rect(q-vec2(-1.,.1),vec2(4.5,2.85));
		vec2 sand=q+.064*vec2(ripple,field);
		float silt=noise2(sand*vec2(2.071,2.79));
		vec3 mud=mix(vec3(.066,.187,.104),vec3(.373,.389,.163),silt*.529+.267*shallow);
		vec3 pool=mix(vec3(.041,.247,.181),vec3(.173,.449,.263),.573*field+.213*shallow);
		base=mix(mud,pool,smoothstep(.015,.919,bank));
		base+=.037*ray((sand+vec2(.093*field,.083*shallow))*6.737,t*.638)+.031*glint;
		float pebble=length(fract(sand*vec2(3.7,4.1))-.5);
		base*=1.-.241*(1.-smoothstep(.04,.12,pebble))*step(.623,silt);
		glow+=vec3(.167,.198,.131)*glint;
		if(edge>0.){
			base=mix(vec3(.067,.124,.018),vec3(.283,.399,.064),.594*field+.299*shallow);
			glow=vec3(.0);
		}
	}else if(chapter==34){
		vec2 sky=q+vec2(.031*sin(q.y*1.81+t),.046*ripple);
		float wisp=.5+.5*cos(.32*sky.x-.978*sky.y+.241*t+1.789*field);
		base=mix(vec3(.014,.019,.079),vec3(.093,.067,.303),wisp*.63+.35*shallow);
		glow+=vec3(.039,.072,.146)*glint;
		glow+=vec3(.016,.109,.137)*smoothstep(.59,.964,wisp)*field;
		vec2 uv=sky*vec2(1.542,1.83);
		float id=hash(floor(uv));
		float sparkle=(1.-smoothstep(.0,.051,length(fract(uv)-.5)))*step(.826,id);
		glow+=vec3(.419,.493,.579)*sparkle*(.69+.31*cos(id*41.+t*2.951));
	}else if(chapter==33){
		base*=vec3(1.427,.737,1.134);
	}
	float cutoff=smoothstep(.08,2.17,edge);
	base*=1.-.639*cutoff;
	glow*=1.-.614*cutoff;
	if(OUTPUT_IS_SRGB){
		base=pow(max(vec3(.0),base),vec3(.686));
		glow=pow(max(vec3(.0),glow),vec3(.751))*.84;
	}
	ALBEDO=base;
	EMISSION=glow+base*.22;
	ROUGHNESS=.461;
	SPECULAR=.22;
}

