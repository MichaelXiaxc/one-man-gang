shader_type spatial;
render_mode diffuse_burley;
uniform int chapter;
uniform float clock_time;
uniform float warning;
varying vec3 world;
varying float side;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	side=1.-step(.651,NORMAL.y);
}
float hash(vec2 p){
	vec3 q=fract(p.xyx*vec3(.1134,.1427,.1386));
	q+=dot(q.zxy,q.xyz+29.147);
	return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p){
	vec2 a=floor(p);
	vec2 b=smoothstep(vec2(.0),vec2(1.),fract(p));
	return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+vec2(1.)),b.x),b.y);
}
float edge(float v){
	float aa=max(.004,fwidth(v)*.58);
	return 1.-smoothstep(-aa,aa,v);
}
float line(float u,float w){return edge(abs(u)-w);}
float rect(vec2 p,vec2 size){
	vec2 d=abs(p)-size;
	return length(max(vec2(.0),d))+min(.0,max(d.x,d.y));
}
float seg(vec2 p,vec2 a,vec2 b){
	vec2 d=b-a;
	return length(p-a-d*clamp(dot(p-a,d)/max(.0001,dot(d,d)),.0,1.));
}
float tile(vec2 p){
	vec2 f=.5-abs(fract(p)-.5);
	return min(f.x,f.y);
}
float wash(vec2 p,vec2 size){
	vec2 d=p/size;
	return 1./(1.+2.1*dot(d,d));
}

vec3 wharf(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	vec2 uv=p*vec2(.659,1.366);
	uv.x+=.5*mod(floor(uv.y),2.);
	float h=hash(floor(uv));
	float seam=tile(uv);
	vec3 stone=mix(vec3(.058,.081,.149),vec3(.193,.27,.366),.307*cloud+.293*h+.122*fleck);
	stone*=.568+.432*smoothstep(.0,.024,seam);
	stone+=.026*line(seam-.054,.014);
	float r=rect(p-vec2(.0,-.485),vec2(9.1,4.825));
	float sill=rect(p-vec2(.0,-.485),vec2(8.791,4.516))-.309;
	float along=abs(p.x)<9.1?p.x:p.y;
	vec3 copper=vec3(.541,.251,.068);
	stone=mix(stone,vec3(.013,.06,.109),line(sill-.173,.178));
	float bead=length(vec2(fract(along*1.361)-.5,(sill-.178)*.942));
	stone=mix(stone,copper,line(bead-.144,.017));
	stone=mix(stone,copper,max(line(sill-.383,.024),line(r-.031,.029)));
	float rim=-rect(p-vec2(-.05,.345),vec2(12.6,7.775));
	stone=mix(stone,vec3(.034,.077,.147),line(rim,.271));
	stone=mix(stone,copper,line(rim-.277,.014));
	lamp+=vec3(.029,.133,.221)*exp(-max(.0,r)*2.608);
	lamp+=vec3(.317,.091,.013)*wash(p-vec2(-6.67,-7.31),vec2(2.147,2.318));
	lamp+=vec3(.353,.079,.016)*wash(p-vec2(7.6,-7.28),vec2(2.394,2.273));
	rough=.49;
	return stone;
}

vec3 fairground(vec2 p,float fleck,float cloud,inout float rough){
	// A clay fan is set into the grass below the open air stand.
	vec2 q=p-vec2(-.616,.214);
	float ring=length(q*vec2(.584,.987))-5.724;
	float radius=q.x>.0?abs(q.y*.987)-5.724:ring;
	float grass=.597+.19*mod(floor(p.x*.623),2.)+.187*cloud;
	vec3 field=vec3(.201,.253,.08)*(grass+.13*fleck);
	field+=vec3(.024,.063,.016)*noise2(p*vec2(17.3,2.47));
	vec3 clay=mix(vec3(.018,.093,.191),vec3(.066,.298,.364),.379*cloud+.393*fleck);
	vec3 lane=mix(field,clay,line(radius,.886));
	vec3 chalk=vec3(.84,.893,.692)*(.637+.298*fleck);
	float mark=max(line(radius-.777,.039),line(radius+.761,.038));
	mark=max(mark,line(radius,.021));
	float angle=q.x<0.?atan(q.y,-q.x*.584):sign(q.y)*(1.57+q.x*.163);
	lane=mix(lane,chalk,.89*mark);
	lane=mix(lane,chalk,.48*line(radius-.382,.331)*step(.959,fract(angle*5.109)));
	lane=mix(lane,vec3(.963,.399,.054),line(radius-.637,.089)*.822);
	float specks=step(.986,fleck)*smoothstep(.35,.563,cloud)*edge(-.879-radius);
	lane+=vec3(.129,.187,.084)*specks;
	float sun=wash(p-vec2(-12.,3.117),vec2(7.501,11.72));
	lane*=1.-.21*sun;
	rough=.846;
	return lane;
}

vec3 magic(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	// A portable velvet floor laid across the boards at a slight angle.
	vec2 q=mat2(vec2(.9883,.1525),vec2(-.1525,.9883))*p;
	vec2 board=p*vec2(.351,1.74);
	board.x+=.5*mod(floor(board.y),2.);
	vec3 floorboards=vec3(.087,.036,.089)*(.79+.183*hash(floor(board))+.11*fleck);
	floorboards*=.71+.29*smoothstep(.0,.018,tile(board));
	float frame=rect(q,vec2(9.239,3.951))-.819;
	vec2 cell=mat2(vec2(.707107,.707107),vec2(-.707107,.707107))*q*.666;
	float check=mod(floor(cell.x)+floor(cell.y),2.);
	vec3 silk=mix(vec3(.099,.039,.212),vec3(.207,.103,.328),check);
	silk*=.779+.083*fleck+.196*cloud;
	silk*=.853+.147*smoothstep(.0,.014,tile(cell));
	vec3 gold=vec3(.677,.291,.061);
	vec3 rug=mix(floorboards,silk,edge(frame));
	rug=mix(rug,vec3(.136,.009,.061),line(frame,.337));
	rug=mix(rug,gold,line(abs(frame)-.286,.041));
	rug=mix(rug,vec3(.417,.052,.164),line(abs(frame)-.152,.019));
	float along=abs(q.x)>9.3?q.y:q.x;
	float jewel=abs(fract(along*1.31)-.5)+abs(frame)*1.538;
	rug=mix(rug,gold*.921,edge(jewel-.173));
	float t=clock_time;
	float a=wash(p-vec2(7.93+1.41*sin(.84*t),-4.52+1.26*cos(t*.636)),vec2(2.64,3.61));
	float b=wash(p-vec2(-7.76+.7*cos(.79*t),4.33+1.96*sin(.791*t)),vec2(2.17,3.199));
	lamp+=vec3(.124,.037,.097)*a+vec3(.029,.057,.117)*b;
	float flash=step(.975,hash(floor(p*vec2(8.4,9.35))))*step(.894,fleck)*smoothstep(.71,.931,sin(t*2.17+hash(floor(p*6.37))*22.37));
	lamp+=vec3(.367,.158,.069)*flash;
	rough=.712;
	return rug;
}

vec3 gate_weave(vec2 q,vec3 stone,vec3 enamel){
	// A glazed threshold with two courses of fish-scale tile and brass
	// studs records the span even when the high beam is faded.
	float strip=rect(q,vec2(2.683,.386));
	float sidewall=abs(q.y)-.411;
	vec3 gold=vec3(.589,.283,.052);
	vec2 local=q*vec2(2.087,3.478);
	local.x+=.5*mod(floor(local.y),2.);
	float sc=length(vec2(fract(local.x)-.5,fract(local.y)*.542));
	vec3 glaze=mix(enamel*.697,enamel*1.31,smoothstep(.0,.497,sc));
	glaze=mix(glaze,gold,line(sc-.49,.031));
	stone=mix(stone,glaze,edge(strip));
	stone=mix(stone,gold,line(strip-.055,.026));
	stone=mix(stone,vec3(.133,.039,.021),line(strip-.147,.042));
	stone=mix(stone,gold,edge(length(vec2(fract(q.x*1.783)-.5,sidewall*1.77-.221))-.068)*edge(abs(q.x)-2.27));
	return stone;
}

vec3 dragon(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	vec2 uv=(p+vec2(.48,.0))*vec2(.611,1.162);
	uv.x+=.5*mod(floor(uv.y),2.);
	float wear=noise2(p*vec2(3.06,6.37))*.187+.817*cloud;
	float n=hash(floor(uv))*.284+wear*.453+.107*fleck;
	float seam=tile(uv);
	vec3 road=mix(vec3(.139,.071,.081),vec3(.429,.233,.179),n);
	road*=.527+.473*smoothstep(.0,.024,seam);
	road+=.036*line(seam-.036,.011);
	vec2 strip=p+vec2(.0,.071);
	float y=abs(strip.y)-5.463;
	float edge_lane=min(abs(y),abs(abs(p.x)-10.731));
	road=mix(road,vec3(.081,.026,.032),line(edge_lane,.087));
	road=mix(road,vec3(.524,.243,.041),line(edge_lane-.116,.017));
	road=gate_weave(p-vec2(3.7,-2.72),road,vec3(.016,.231,.191));
	road=gate_weave(p-vec2(-2.74,.75),road,vec3(.451,.043,.041));
	float confetti=step(.891,hash(floor(p*vec2(4.86,5.11))))*step(.916,fleck);
	road=mix(road,vec3(.693,.149,.027),confetti*.498);
	lamp+=vec3(.216,.051,.018)*(wash(p-vec2(-10.88,.042),vec2(2.735,7.274))+wash(p-vec2(10.66,.971),vec2(2.458,7.12)));
	rough=.717;
	return road;
}

vec3 market(vec2 p,float fleck,float cloud,inout float rough){
	// Hand-laid hill paving follows the contour of the switchback. Little
	// bands of grass and stray seeds collect at the foot of the terrace.
	float sweep=.37*sin(.316*p.x)+.023*p.x;
	vec2 q=vec2(p.x-.058*p.y,p.y+sweep);
	q+=vec2(noise2(p*1.786),noise2(p*1.94))*.097;
	float y=q.y*1.456;
	vec2 uv=vec2(q.x*(.824+.13*hash(vec2(floor(y),.739))),y);
	uv.x+=.463*mod(floor(y),2.);
	float h=hash(floor(uv));
	float flag=rect((fract(uv)-.5)*vec2(1.34,1.),vec2(.489,.348))-.126;
	vec3 stone=mix(vec3(.254,.137,.082),vec3(.624,.419,.242),.122+.34*h+.34*cloud+.11*fleck);
	stone*=.646+.354*edge(flag);
	stone+=line(flag+.043,.011)*vec3(.046,.028,.013);
	float verge=rect(vec2(q.x,q.y-.303),vec2(9.227,3.563))-2.163;
	float leaf=noise2(p*3.277)+.122*fleck;
	vec3 turf=mix(vec3(.051,.143,.029),vec3(.396,.401,.046),.217*leaf+.171*fleck+.603*cloud);
	float patch=edge(-verge-.24*leaf+.15);
	stone=mix(stone,turf,patch);
	stone+=patch*step(.942,h)*step(.87,fleck)*vec3(.422,.263,.044);
	float contour=line(verge+.196,.198);
	float joints=tile(vec2(q.x+q.y*.176,q.y-q.x*.237)*1.887);
	vec3 border=vec3(.593,.376,.171)*(.738+.134*fleck+.186*cloud);
	stone=mix(stone,border*(.721+.28*smoothstep(.0,.05,joints)),contour);
	stone*=1.-.314*line(verge+.426,.038);
	float glint=wash(vec2(p.x+4.,p.y+2.46),vec2(13.281,6.937));
	float sun=noise2(vec2(p.x*.186+p.y*.116-clock_time*.016,p.y*.054))*.183;
	stone*=.792+.273*glint+sun;
	rough=.863;
	return stone;
}

vec3 printshop(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	// The workroom has old green boards, with natural grain cutting
	// through the varnish and a dark red wood inlay close to the wall.
	vec2 q=p.yx;
	float border=rect(p-vec2(.03,.13),vec2(10.452,5.463));
	if(border>.0)q=q.yx;
	vec2 uv=q*vec2(.328,1.517);
	uv.x+=hash(vec2(floor(uv.y),.917));
	float seam=tile(uv);
	float plank=hash(floor(uv));
	float grain=noise2(q*vec2(.52,7.641)+plank);
	float mark=noise2(q*vec2(.871,19.81)+grain);
	float gn=.44*plank+.21*grain+.17*mark+.073*fleck+.13*cloud;
	vec3 ink=mix(vec3(.023,.043,.052),vec3(.103,.223,.196),gn);
	vec3 timber=mix(vec3(.088,.03,.031),vec3(.31,.131,.069),gn);
	vec3 floorboards=mix(ink,timber,step(.0,border));
	floorboards*=.542+.458*smoothstep(.0,.019,seam);
	float nail=length((abs(fract(uv)-.5)-vec2(.467,.382))*vec2(4.62,1.));
	floorboards=mix(floorboards,vec3(.273,.146,.051),edge(nail-.023));
	floorboards=mix(floorboards,vec3(.118,.02,.018),line(border,.228));
	floorboards=mix(floorboards,vec3(.348,.141,.037),line(abs(border)-.187,.021));
	float along=abs(p.x)>10.181?p.y:p.x;
	float motif=rect(vec2(fract(along*1.72)-.5,border*2.13),vec2(.266,.157));
	floorboards=mix(floorboards,vec3(.516,.239,.037),line(motif,.032)*edge(abs(border)-.146));
	vec2 n=p*vec2(1.21,1.46);
	vec2 stain=fract(n)-.5+.091*grain;
	float splash=length(stain*vec2(.966,.773))+.037*fleck;
	float dot_size=hash(floor(n))*.176;
	float streak=max(edge(splash-dot_size),edge(length(stain-vec2(.156,.233))-dot_size*.367));
	streak=max(streak,edge(length(stain+vec2(.207,.049))-dot_size*.238));
	float inkdrop=streak*step(.89,hash(floor(n)))*step(.471,border);
	floorboards=mix(floorboards,vec3(.005,.012,.018),inkdrop*.687);
	lamp+=vec3(.122,.042,.013)*wash(p-vec2(-7.471,-7.31),vec2(2.547,3.071));
	lamp+=vec3(.136,.049,.014)*wash(p-vec2(6.853,-7.261),vec2(2.234,3.137));
	rough=.537+.079*cloud;
	return floorboards;
}

vec3 parade(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	// The track is laid on an iced sheet cake. Scallops on its outside
	// and grains of coloured sugar leave the inside clear for the race.
	vec2 uv=p-vec2(.0,.17);
	vec2 grid=mat2(vec2(.70711,.70711),vec2(-.70711,.70711))*uv*.568;
	float joint=tile(grid);
	float check=mod(floor(grid.x)+floor(grid.y),2.);
	float syrup=noise2(p*.387);
	vec3 fudge=mix(vec3(.231,.056,.093),vec3(.392,.116,.153),.5*cloud+.343*syrup+.139*fleck);
	vec3 center=mix(vec3(.053,.192,.241),vec3(.091,.302,.311),check*.339+.356*syrup+.273*cloud);
	center*=.85+.15*smoothstep(.0,.021,joint);
	vec2 f=fract(grid)-.5;
	center+=vec3(.016,.021,.031)*edge(length(f)-.079);
	float wave=rect(uv,vec2(6.717,1.929))-4.412;
	float ang=atan(uv.y,uv.x*.6261);
	float fringe=wave-.097*cos(ang*33.);
	vec3 icing=mix(center,fudge,smoothstep(-.13,-.06,fringe));
	vec3 cream=vec3(.784,.474,.361);
	vec3 cherry=vec3(.682,.083,.151);
	icing=mix(icing,cherry,line(fringe,.211));
	icing=mix(icing,cream,line(abs(fringe)-.133,.047));
	icing=mix(icing,vec3(.916,.407,.17),line(fringe-.296,.023));
	vec2 tile_coord=p*vec2(2.672,2.936);
	float h=hash(floor(tile_coord));
	vec2 local=fract(tile_coord)-.5;
	vec2 dir=vec2(cos(h*76.),sin(h*76.));
	float jimmie=edge(seg(local,-.176*dir,.176*dir)-.084)*step(.564,h)*step(.373,wave);
	vec3 sugar=h>.79?vec3(.849,.364,.061):(h>.693?vec3(.213,.604,.536):cream);
	icing=mix(icing,sugar,jimmie*.791);
	float r=wash(p,vec2(11.571,6.277));
	icing*=.672+.406*r+.092*fleck;
	lamp+=vec3(.219,.026,.059)*wash(abs(p)-vec2(9.277,5.176),vec2(2.621,2.307));
	lamp+=vec3(.009,.061,.104)*r;
	rough=.614+.121*cloud;
	return icing;
}

float pool_distance(vec2 p){
	// Follow all six sides of the harbour. The middle of the south
	// sill is interrupted by the shallow landing and has no kerbstone.
	vec2 a=vec2(-9.7,-5.3), b=vec2(6.6,-5.3), c=vec2(6.6,-1.2);
	vec2 d=vec2(3.1,3.4), e=vec2(-6.24,3.4), f=vec2(-9.7,-.66);
	float ds=min(seg(p,a,b),seg(p,b,c));
	ds=min(ds,seg(p,c,d));
	ds=min(ds,seg(p,d,vec2(-1.13,3.4)));
	ds=min(ds,seg(p,vec2(-5.83,3.4),e));
	return min(ds,min(seg(p,e,f),seg(p,f,a)));
}

vec3 palace(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	float shore=pool_distance(p);
	vec2 uv=p*vec2(.811,1.353);
	uv.x+=.5*mod(floor(uv.y),2.);
	float shine=hash(floor(uv));
	float seam=tile(uv);
	vec3 inlay=vec3(.759,.361,.073);
	vec3 tint=mix(vec3(.047,.035,.083),vec3(.213,.148,.181),.38*cloud+.31*shine+.19*fleck);
	float blue=wash(p-vec2(-4.3,.76),vec2(8.781,5.783));
	tint+=vec3(.009,.026,.066)*blue;
	tint*=.514+.486*smoothstep(.0,.032,seam);
	tint+=.021*line(seam-.063,.014);
	// Inset plaques at the perimeter: folded brass and red stone.
	float quay=-rect(p-vec2(-.05,.345),vec2(12.448,7.623))+.063;
	float along=abs(p.y-.345)>7.034?p.x:p.y;
	vec2 scale=vec2(fract(along*.897)-.5,(quay-.266)*1.3);
	float shell=abs(length(scale)-.273);
	float roof=max(line(shell,.018),line(scale.y,.013)*step(.29,abs(scale.x)));
	vec3 border=mix(vec3(.243,.023,.033),inlay,roof);
	tint=mix(tint,border,line(quay-.266,.259));
	tint=mix(tint,inlay,max(line(quay,.024),line(quay-.541,.023)));
	// Pale quarried stone, a patinated copper band and a gold lip.
	vec3 jade=vec3(.009,.129,.141)*(.64+.35*cloud+.18*fleck);
	vec3 limestone=mix(vec3(.224,.144,.119),vec3(.513,.392,.311),.32*cloud+.46*shine+.13*fleck);
	tint=mix(tint,limestone,line(shore,.426));
	tint=mix(tint,jade,line(shore-.209,.132));
	tint=mix(tint,inlay,line(shore-.205,.017));
	tint=mix(tint,inlay,max(line(shore-.431,.023),line(shore-.029,.023)));
	float slip=rect(p-vec2(-3.48,3.75),vec2(2.35,.35));
	vec2 grooves=vec2((p.x+5.83)/.5875,(p.y-3.4)/.7);
	float join=abs(fract(grooves.x)-.5);
	vec3 ramp=mix(vec3(.086,.139,.139),vec3(.421,.281,.129),.603+.183*cloud+world.y*2.923);
	ramp*=.833+.127*fleck+.082*hash(floor(grooves));
	ramp*=1.-.421*line(join-.5,.021);
	ramp+=.064*line(abs(grooves.y-.5)-.32,.023);
	tint=mix(tint,ramp,edge(slip));
	tint=mix(tint,inlay,line(abs(p.x+3.48)-2.344,.034)*line(p.y-3.774,.387));
	float t=clock_time;
	float riverside=exp(-shore*1.907);
	lamp+=vec3(.021,.094,.114)*riverside*(.764+.194*sin(p.y*2.43+p.x*.96+t*1.39));
	lamp+=vec3(.316,.093,.014)*(wash(p-vec2(-8.557,-6.683),vec2(3.37,2.46))+wash(p-vec2(6.583,-6.996),vec2(2.36,2.75)));
	lamp+=vec3(.173,.079,.014)*wash(p-vec2(-1.47,-7.319),vec2(3.14,2.41));
	lamp+=vec3(.104,.032,.009)*wash(p-vec2(7.943,6.767),vec2(5.78,2.1));
	rough=.471+.136*shine;
	return tint;
}

void fragment(){
	vec2 p=world.xz;
	float fleck=hash(floor(p*89.1));
	float cloud=noise2(p*.61);
	vec3 lamp=vec3(.0);
	vec3 ground=vec3(.247,.186,.161);
	float rough=.631;
	if(side>.5){
		ground=vec3(.041,.047,.097)*(.67+.32*cloud);
		ground=mix(ground,vec3(.227,.117,.049),line(world.y+.067,.027));
	}else{
		if(chapter==41)ground=wharf(p,fleck,cloud,lamp,rough);
		if(chapter==42)ground=fairground(p,fleck,cloud,rough);
		if(chapter==43)ground=magic(p,fleck,cloud,lamp,rough);
		if(chapter==44)ground=dragon(p,fleck,cloud,lamp,rough);
		if(chapter==45)ground=market(p,fleck,cloud,rough);
		if(chapter==46)ground=printshop(p,fleck,cloud,lamp,rough);
		if(chapter==47)ground=parade(p,fleck,cloud,lamp,rough);
		if(chapter==48)ground=palace(p,fleck,cloud,lamp,rough);
		float rim=-rect(p-vec2(-.05,.345),vec2(12.6,7.775));
		ground*=.62+.38*smoothstep(.0,.653,rim);
		lamp+=vec3(.003,.081,.062)*wash(p-vec2(-8.25,6.22),vec2(1.97,1.182));
		if(warning>.1){
			vec3 siren=mix(vec3(.082,.002,.013),vec3(.002,.025,.089),smoothstep(-.66,.66,-sin(clock_time*12.)));
			lamp+=siren*wash(p-vec2(-8.93,3.45),vec2(3.46,4.41));
		}
	}
	if(OUTPUT_IS_SRGB){
		ground=pow(max(vec3(.0),ground),vec3(.686));
		lamp=pow(max(vec3(.0),lamp),vec3(.75))*.84;
	}
	ALBEDO=ground;
	EMISSION=lamp;
	ROUGHNESS=rough;
	SPECULAR=.235;
}
