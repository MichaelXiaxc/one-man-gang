shader_type spatial;
render_mode diffuse_burley;
uniform int chapter;
uniform float clock_time;
uniform float warning;
uniform bool outside=false;
uniform vec3 primary:source_color;
uniform vec3 secondary:source_color;
uniform vec3 trim:source_color;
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
float mask(float d){
	float aa=max(.004,fwidth(d)*.55);
	return 1.-smoothstep(-aa,aa,d);
}
float line(float d,float w){return mask(abs(d)-w);}
float rect(vec2 a,vec2 size){
	vec2 d=abs(a)-size;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.);
}
float tile_edge(vec2 a){
	vec2 d=.5-abs(fract(a)-.5);
	return min(d.x,d.y);
}
float pool(vec2 a,vec2 r){
	vec2 d=a/r;
	return 1./(1.+dot(d,d)*1.7);
}
float spot(vec2 a,float s){return mask(length(a)-s);}

vec3 quay(float grain,float cloud){
	vec2 stone=p*vec2(.937,1.857);
	stone.x+=.5*mod(floor(stone.y),2.);
	float h=hash(floor(stone));
	vec3 base=mix(vec3(.417,.28,.197),vec3(.62,.478,.328),.47*h+.36*cloud);
	base*=.68+.32*smoothstep(0.,.046,tile_edge(stone));
	base+=.036*line(tile_edge(stone)-.05,.015);
	if(p.x>=6.9 && p.y<3.55){
		vec2 tile=p*vec2(2.25,1.67);
		float glaze=hash(floor(tile));
		vec3 red=mix(vec3(.35,.116,.062),vec3(.654,.225,.117),glaze*.47+cloud*.48);
		red*=.71+.27*cos(tile.x*6.28318);
		red*=.664+.336*smoothstep(.0,.098,fract(tile.y));
		base=mix(red,base,.39);
	}else if(p.y> -2.7 && p.y<1. && p.x> -5.6 && p.x<6.9){
		vec2 tile=p*vec2(1.67,1.93);
		tile.y+=.5*mod(floor(tile.x),2.);
		float stone_tint=hash(floor(tile));
		base=mix(vec3(.592,.424,.288),vec3(.842,.712,.504),.59*stone_tint+.21*cloud);
		base*=.74+.26*smoothstep(0.,.039,tile_edge(tile));
		float lip=abs(p.y+.85);
		base=mix(base,vec3(.147,.236,.184),line(lip-1.428,.093)*.75);
		base=mix(base,vec3(.732,.404,.14),line(lip-1.286,.029));
	}
	return base*(.91+.127*grain);
}

vec3 wash(float grain,float cloud,inout vec3 light,inout float rough){
	vec2 tile=p*.746;
	float h=hash(floor(tile));
	vec3 paint=mix(primary,secondary,.21*h+.54*cloud);
	vec2 q=(p-vec2(-.75,1.39))*vec2(.755,1.);
	float r=length(q);
	float entrance=mask(q.y*.921-q.x*.499-4.27);
	float inner=length((q+vec2(.101,.297))*vec2(.887,1.107));
	float crescent=mask(r-7.03)*mask(2.867-inner);
	paint=mix(paint,vec3(.049,.178,.226),crescent*.684);
	paint=mix(paint,vec3(.015,.329,.494),line(inner-3.257,.241)*.83);
	paint=mix(paint,vec3(.826,.61,.128),line(inner-3.483,.072)*.93);
	paint=mix(paint,vec3(.598,.814,.852),line(r-6.92,.117)*.81*entrance);
	paint=mix(paint,vec3(.74,.807,.787),line(r-5.48,.046)*step(0.,cos(atan(q.x,q.y+.001)*29.))*.48*entrance);
	float rubber=line(abs(r-5.0)-.873,.168)*(.6+.4*step(.523,fract(r*17.42)));
	paint*=1.-.236*rubber;
	paint*=.55+.45*smoothstep(.001,.023,tile_edge(tile));
	paint+=.024*line(tile_edge(tile)-.032,.011);
	float wet=smoothstep(.551,.62,cloud+.117*noise2(p*1.31));
	float ripple=noise2(vec2(p.x,p.y*8.23)+clock_time*.28);
	float shine=.073+.213*smoothstep(.42,.956,ripple);
	light+=vec3(.19,.43,.52)*wet*shine;
	paint*=.954+.092*grain-.134*wet;
	rough=.614-.327*wet;
	return paint;
}

vec3 tiles(float grain,float cloud,inout float rough){
	vec2 grid=(p+vec2(.3,.21))*.995;
	vec2 q=fract(grid)-.5;
	float h=hash(floor(grid));
	float r=length(q);
	vec3 stone=mix(vec3(.67,.416,.227),vec3(.814,.671,.401),.47*cloud+.46*h);
	float point=max(abs(q.x),abs(q.y));
	float corner=mask(.811-abs(q.x)-abs(q.y));
	float cross=mask(.331-min(abs(q.x),abs(q.y)));
	vec3 jade=vec3(.032,.298,.255);
	stone=mix(stone,vec3(.717,.285,.075),cross*.372);
	stone=mix(stone,jade,corner*.852);
	stone*=.66+.34*smoothstep(.0,.022,.5-point);
	vec2 walk=abs(p-vec2(.03,.21))*vec2(.729,1.);
	float arc=max(max(walk.x,walk.y),dot(walk,vec2(.699)));
	float stripe=abs(arc-4.618);
	float motif=abs(max(max(abs(q.x),abs(q.y)),dot(abs(q),vec2(.707)))-.327);
	vec3 band=mix(vec3(.027,.205,.222),vec3(.163,.421,.374),h);
	band=mix(band,vec3(.871,.502,.139),line(motif,.029));
	stone=mix(stone,band,line(stripe,.373)*.76);
	stone=mix(stone,vec3(.474,.153,.066),line(stripe-.451,.058));
	stone*=.864+.092*cloud;
	stone*=1.-.143*mask(.36-cloud)*(.67+.33*noise2(p*2.33));
	rough=.528;
	return stone*(.949+.084*grain);
}

vec3 stadium(float grain,float cloud){
	float z=p.y;
	float stripe=mod(floor((p.x+.31)*.674),2.);
	vec3 grass=mix(vec3(.091,.283,.099),vec3(.228,.487,.163),.53*cloud+.26*stripe);
	vec3 c=grass*(.87+.233*grain);
	if(z< -2.37){
		c=mix(vec3(.431,.152,.068),vec3(.741,.343,.122),.313*grain+.436*cloud);
		c*=.904+.107*noise2(vec2(p.x*.34,p.y*17.61));
		c=mix(c,vec3(.868,.746,.486),line(abs(z+4.23)-1.546,.064));
		if(abs(p.x)<10.45){
			float x=abs(p.x);
			c=mix(c,vec3(.889,.763,.523),line(fract((x+.105)*.648)-.5,.041)*mask(.965-abs(z+4.23))*.82);
		}
	}else if(z>1.388 && z<5.326){
		vec2 planks=p*vec2(.281,2.88);
		planks.x+=.5*mod(floor(planks.y),2.);
		float h=hash(floor(planks));
		c=mix(vec3(.341,.239,.169),vec3(.549,.401,.256),h*.481+cloud*.306);
		c*=.76+.24*smoothstep(.0,.057,tile_edge(planks));
		c*=.914+.083*grain;
	}
	float border=min(abs(z+2.396),min(abs(z-1.378),abs(z-5.354)));
	c=mix(c,vec3(.055,.178,.146),line(border,.119));
	c=mix(c,vec3(.912,.889,.659),line(border,.033));
	return c;
}

vec3 dance(float grain,float cloud,inout vec3 light,inout float rough){
	vec2 q=mat2(vec2(.7071,.7071),vec2(-.7071,.7071))*p;
	vec2 unit=q*.801;
	float parity=mod(floor(unit.x)+floor(unit.y),2.);
	vec2 planks=mix(unit,unit.yx,parity)*vec2(4.,1.);
	float h=hash(floor(planks));
	vec3 c=mix(vec3(.292,.115,.089),vec3(.682,.364,.198),h*.491+parity*.149+cloud*.281);
	c*=.82+.18*smoothstep(.001,.054,tile_edge(planks));
	c*=.74+.26*smoothstep(.0,.023,tile_edge(unit));
	float outline=rect(p-vec2(.04,.0),vec2(8.327,5.141));
	float edge=abs(outline);
	c=mix(c,vec3(.538,.082,.138),mask(.063-outline)*.81);
	c=mix(c,vec3(.932,.562,.185),line(edge-.167,.056));
	c=mix(c,vec3(.831,.424,.133),line(edge-.341,.026));
	float beam=.3+.7*noise2(q*vec2(.88,.127)+clock_time*.063);
	light+=vec3(.119,.07,.041)*beam;
	rough=.466;
	return c*(.94+.081*grain);
}

vec3 jetty(float grain,float cloud,inout float rough){
	vec2 q=p;
	if(p.y>=-5.2&&p.y<=4.45)q=p.yx;
	vec2 unit=q*vec2(.319,2.563);
	unit.x+=.5*mod(floor(unit.y),2.);
	float h=hash(floor(unit));
	vec3 c=mix(vec3(.096,.072,.093),vec3(.381,.255,.182),h*.54+cloud*.38);
	c*=.548+.452*smoothstep(.001,.065,tile_edge(unit));
	c*=.794+.184*noise2(unit*vec2(1.,8.64))+.068*grain;
	float fibres=noise2(vec2(q.x*1.093+37.*h,q.y*38.39+3.*h));
	c*=.871+.153*fibres;
	c+=.032*line(tile_edge(unit)-.071,.022);
	vec2 pin=(abs(fract(unit)-.5)-vec2(.446,.249))*vec2(3.135,.389);
	c=mix(c,vec3(.036,.026,.028),spot(pin,.031)*.66);
	c+=.082*spot(pin+vec2(.0,.006),.013);
	float water=rect(p-vec2(.5,-.375),vec2(8.5,4.825));
	float edge=rect(p-vec2(-.05,.345),vec2(12.6,7.775));
	float border=min(-edge,water);
	float drift=noise2(q*1.2)+.328*noise2(q*3.54)+.044*(grain-.5);
	float snow=1.-smoothstep(.09,.26,border-.62*drift);
	snow=max(snow,smoothstep(.628,.771,cloud+.097*drift+.041*(grain-.47)));
	snow=max(snow,.212*smoothstep(.756,.819,noise2(q*vec2(3.327,16.62))));
	vec3 rime=mix(vec3(.227,.403,.499),vec3(.61,.814,.871),drift*.68);
	rime+=.089*grain;
	rime+=.145*step(.972,grain)*step(.39,cloud);
	c=mix(c,rime,snow*.882);
	c=mix(c,vec3(.76,.591,.153),line(water-.504,.06)*.69);
	rough=.542+snow*.167;
	return c;
}

void fragment(){
	float edge=-rect(p-vec2(-.05,.345),vec2(12.6,7.775));
	float grain=hash(floor(p*59.));
	float cloud=noise2(p*.567);
	vec3 base=primary;
	vec3 light=vec3(0.);
	float rough=.687;
	if(outside){
		base=vec3(.024,.033,.048)*(.71+.69*cloud);
		if(chapter==25)base=vec3(.161,.072,.043)*(.77+.551*cloud);
		if(chapter==26 || chapter==27)base=vec3(.015,.079,.054)*(.57+cloud);
	}else{
		if(chapter==23)base=quay(grain,cloud);
		else if(chapter==24)base=wash(grain,cloud,light,rough);
		else if(chapter==25)base=tiles(grain,cloud,rough);
		else if(chapter==26)base=stadium(grain,cloud);
		else if(chapter==27)base=dance(grain,cloud,light,rough);
		else if(chapter==28)base=jetty(grain,cloud,rough);
		base*=.68+.32*smoothstep(.0,.85,edge);
		light+=vec3(.003,.116,.085)*pool(p-vec2(-8.25,6.22),vec2(2.,1.26));
		if(warning>.1){
			vec3 siren=mix(vec3(.078,.002,.013),vec3(.002,.025,.089),smoothstep(-.66,.66,-sin(clock_time*12.)));
			light+=siren*pool(p-vec2(-8.93,3.45),vec2(3.46,4.41));
		}
	}
	if(OUTPUT_IS_SRGB){
		base=pow(max(vec3(0.),base),vec3(.685));
		light=pow(max(vec3(0.),light),vec3(.75))*.84;
	}
	ALBEDO=base;
	EMISSION=light;
	ROUGHNESS=rough;
	SPECULAR=.21;
}

