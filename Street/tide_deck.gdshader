shader_type spatial;
render_mode diffuse_burley;
uniform int chapter;
uniform float clock_time;
uniform float warning;
varying vec3 world;
varying float lining;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	lining=1.-step(.68,NORMAL.y);
}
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
	float aa=max(.005,fwidth(d)*.55);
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
float seg(vec2 a,vec2 b,vec2 q){
	vec2 v=q-a;
	vec2 d=b-a;
	return length(v-d*clamp(dot(v,d)/max(.0001,dot(d,d)),0.,1.));
}
float board(vec2 q){
	vec2 cell=q*vec2(.309,2.413);
	cell.x+=.5*mod(floor(cell.y),2.);
	float h=hash(floor(cell));
	float knot=noise2(q*vec2(1.301,21.83)+17.11*h);
	float fibre=.764+.181*h+.093*knot;
	fibre*=.66+.34*smoothstep(.0,.043,tile_edge(cell));
	fibre+=.048*line(tile_edge(cell)-.051,.016);
	return fibre;
}
float studs(vec2 cell,float size){
	vec2 corner=abs(fract(cell)-.5)-.417;
	return mask(length(corner)-size);
}

vec3 aquarium(vec2 q,float fleck,float cloud,inout vec3 glow,inout float rough){
	float west=rect(q+vec2(5.5,.5),vec2(2.5,3.5));
	float east=rect(q-vec2(3.5,-.75),vec2(4.5,4.25));
	float edge=min(west,east);
	vec2 grid=q*mat2(vec2(.707,.707),vec2(-.707,.707))*.816;
	float h=hash(floor(grid));
	vec3 brass=vec3(.561,.239,.058);
	vec3 patina=vec3(.031,.209,.172);
	vec3 black=vec3(.018,.035,.044);
	vec3 steel=mix(vec3(.067,.099,.093),vec3(.236,.263,.207),h*.348+cloud*.421);
	float seam=tile_edge(grid);
	steel*=.567+.433*smoothstep(.0,.018,seam);
	float diamond=abs(fract(grid.x)-.5)+abs(fract(grid.y)-.5);
	steel=mix(steel,patina,mask(.813-diamond)*.733);
	steel=mix(steel,brass,line(.823-diamond,.017)*.517);
	steel=mix(steel,black,studs(grid,.026));
	steel+=.057*line(seam-.03,.009);
	if(world.y< -1.){
		float grate=mask(.217-tile_edge(q*vec2(2.474,3.696)));
		glow+=vec3(.002,.061,.058)*exp(-abs(edge)*1.94);
		return mix(black*.447,patina*.196,grate);
	}
	float stripe=step(.5,fract((q.x+q.y)*1.316));
	steel=mix(steel,brass,line(edge-.242,.232));
	steel=mix(steel,black,line(edge-.289,.064));
	steel=mix(steel,mix(patina,brass,stripe),line(edge-.116,.062));
	steel=mix(steel,brass,line(edge-.506,.024));
	rough=.51;
	return steel*(.92+.147*fleck);
}

vec3 post(vec2 q,float fleck,float cloud,inout float rough){
	float basin=rect(q-vec2(.0,-.525),vec2(9.,4.825));
	float pier=-rect(q-vec2(.0,-.5),vec2(3.6,1.9));
	float edge=max(basin,pier);
	float ramp=mask(rect(q-vec2(-5.5,4.741),vec2(2.5,.462)));
	vec2 plank=q;
	if(abs(q.x)>9. && q.y<4.3 && q.y> -5.35)plank=q.yx;
	vec3 honey=mix(vec3(.516,.243,.078),vec3(.78,.435,.194),cloud)*board(plank);
	vec3 blue=vec3(.021,.149,.246);
	vec3 cream=vec3(.87,.751,.534);
	vec3 red=vec3(.742,.068,.043);
	float stamps=fract(.77*(q.x+q.y));
	vec3 stripe=mix(blue,red,step(.5,stamps));
	stripe=mix(stripe,cream,step(.521,fract(stamps*2.)));
	if(pier>0.)honey=mix(vec3(.139,.391,.386),vec3(.272,.549,.474),cloud)*board(q.yx);
	honey=mix(honey,blue,line(edge-.144,.173));
	honey=mix(honey,stripe,line(edge-.145,.097));
	honey=mix(honey,cream,line(edge-.372,.032));
	float rib=step(.52,fract(q.y*6.958));
	honey=mix(honey,mix(vec3(.24,.191,.144),vec3(.741,.405,.085),rib*.65),ramp);
	rough=.645;
	return honey*(.949+.112*fleck);
}

vec3 palace(vec2 q,float fleck,float cloud,inout float rough){
	vec2 sushi=q-vec2(0.,-.4);
	float edge=length(sushi)-5.25;
	float a=atan(sushi.x,sushi.y+.00001);
	vec2 mat=q*vec2(.445,.893);
	mat.x+=.5*mod(floor(mat.y),2.);
	float slat=hash(floor(mat));
	vec3 straw=mix(vec3(.326,.169,.084),vec3(.673,.429,.191),cloud*.431+.314*slat);
	straw*=.972+.032*sin(mat.x*293.);
	straw=mix(straw,vec3(.032,.094,.089),line(tile_edge(mat),.018));
	straw=mix(straw,vec3(.536,.315,.069),line(tile_edge(mat)-.033,.004));
	vec3 vermilion=vec3(.363,.023,.047);
	vec3 gold=vec3(.821,.393,.067);
	vec3 lacquer=mix(vermilion,vec3(.139,.019,.038),smoothstep(.14,.93,edge));
	float waves=smoothstep(.75,.949,cos(a*48.))*(1.-smoothstep(.54,.785,edge));
	lacquer=mix(lacquer,gold,waves*.621);
	lacquer=mix(lacquer,gold,line(edge-.221,.048)+line(edge-.927,.041));
	lacquer=mix(lacquer,vec3(.683,.277,.054),line(edge-.601+.088*cos(a*48.),.027));
	float border=mask(edge-1.051);
	rough=.698-.256*border;
	return mix(straw,lacquer,border)*(.913+.127*fleck);
}

vec3 farm(vec2 q,float fleck,float cloud){
	float water=rect(q-vec2(-1.,.1),vec2(4.5,2.85));
	float bank=water+.251*noise2(q*1.617);
	vec2 plank=q.xy;
	if(q.x< -5.5 || q.x>3.5)plank=q.yx;
	vec3 oak=mix(vec3(.346,.149,.054),vec3(.663,.351,.109),.61*cloud)*board(plank);
	vec3 meadow=mix(vec3(.119,.273,.043),vec3(.449,.551,.119),noise2(q*1.137))*(.806+.267*fleck);
	vec3 earth=mix(vec3(.39,.173,.066),vec3(.747,.492,.165),cloud);
	float path=noise2(q*.531)+.236*noise2(q*1.711)+.163*fleck;
	vec3 ground=mix(meadow,earth,smoothstep(.433,.712,path));
	float walk=mask(bank-1.381);
	ground=mix(ground,oak,walk);
	ground=mix(ground,vec3(.227,.112,.044),line(water-.089,.088));
	ground=mix(ground,vec3(.61,.424,.197),line(water-.197,.024));
	return ground*(.947+.099*fleck);
}

vec3 shipyard(vec2 q,float fleck,float cloud,inout vec3 glow,inout float rough){
	vec2 cell=q*vec2(.672,.84);
	float stamp=hash(floor(cell));
	float edge=rect(q-vec2(0.,-.1),vec2(8.3,4.4));
	float seam=tile_edge(cell);
	vec3 ochre=vec3(.805,.342,.026);
	vec3 black=vec3(.021,.027,.044);
	vec3 steel=mix(vec3(.071,.083,.123),vec3(.268,.283,.313),.397*cloud+.36*stamp);
	steel*=.477+.523*smoothstep(.0,.027,seam);
	steel+=.057*line(seam-.032,.01);
	steel=mix(steel,black,studs(cell,.031));
	float grooves=step(.76,fract((q.x+q.y)*7.46))*step(.641,fract((q.x-q.y)*2.053));
	steel+=.041*grooves;
	if(world.y< -.58){
		vec3 shade=mix(steel,vec3(.018,.073,.087),.451);
		shade=mix(shade,black,line(abs(q.y+.13)-2.86,.197));
		glow+=vec3(.021,.096,.107)*exp(-abs(edge)*1.961);
		return shade*.561;
	}
	float chevron=step(.493,fract((q.x+q.y)*1.031));
	steel=mix(steel,black,line(edge-.253,.253));
	steel=mix(steel,mix(black,ochre,chevron),line(edge-.244,.163));
	steel=mix(steel,ochre,line(edge-.541,.042));
	rough=.539;
	return steel*(.88+.172*fleck);
}

vec3 observatory(vec2 q,float fleck,float cloud,inout vec3 glow,inout float rough){
	float edge=seg(vec2(-10.,-5.4),vec2(10.,-5.4),q);
	edge=min(edge,seg(vec2(10.,-5.4),vec2(10.,-2.),q));
	edge=min(edge,seg(vec2(10.,-2.),vec2(4.,4.4),q));
	edge=min(edge,seg(vec2(4.,4.4),vec2(-5.,4.4),q));
	edge=min(edge,seg(vec2(-5.,4.4),vec2(-10.,-1.2),q));
	edge=min(edge,seg(vec2(-10.,-1.2),vec2(-10.,-5.4),q));
	vec2 star=q*mat2(vec2(.7071,.7071),vec2(-.7071,.7071));
	vec2 grid=star*.763;
	float stamp=hash(floor(grid));
	vec3 lapis=mix(vec3(.043,.036,.097),vec3(.19,.167,.283),stamp*.457+cloud*.397);
	vec3 gilt=vec3(.709,.332,.084);
	vec3 midnight=vec3(.018,.017,.067);
	lapis=mix(lapis,midnight,line(tile_edge(grid),.013));
	float dotmark=mask(length(abs(fract(grid)-.5)-.5)-.049);
	lapis=mix(lapis,gilt,.61*dotmark);
	float needle=step(.91,fract(.97*(abs(q.x)+q.y)));
	lapis=mix(lapis,midnight,line(edge-.32,.289));
	lapis=mix(lapis,gilt,line(edge-.12,.071)+line(edge-.508,.035));
	lapis=mix(lapis,gilt,needle*line(edge-.297,.064));
	glow+=vec3(.031,.129,.26)*exp(-edge*4.);
	rough=.441;
	return lapis*(.924+.136*fleck);
}

void fragment(){
	vec2 q=world.xz;
	float grain=hash(floor(q*67.));
	float cloud=noise2(q*.72);
	vec3 glow=vec3(0.);
	vec3 stone=vec3(.06,.064,.096);
	float rough=.671;
	if(lining>.5){
		stone*=.62+.293*cloud;
		stone=mix(stone,vec3(.323,.142,.032),line(world.y+.094,.024));
		stone*=.426+.57*smoothstep(-1.41,.0,world.y);
	}else{
		if(chapter==29)stone=aquarium(q,grain,cloud,glow,rough);
		else if(chapter==30)stone=post(q,grain,cloud,rough);
		else if(chapter==31)stone=palace(q,grain,cloud,rough);
		else if(chapter==32)stone=farm(q,grain,cloud);
		else if(chapter==33)stone=shipyard(q,grain,cloud,glow,rough);
		else if(chapter==34)stone=observatory(q,grain,cloud,glow,rough);
		float edge=-rect(q-vec2(-.05,.345),vec2(12.6,7.775));
		stone*=.648+.352*smoothstep(0.,.762,edge);
		glow+=vec3(.003,.109,.085)*pool(q-vec2(-8.25,6.22),vec2(2.,1.26));
		if(warning>.1){
			vec3 siren=mix(vec3(.078,.002,.013),vec3(.002,.025,.089),smoothstep(-.66,.66,-sin(clock_time*12.)));
			glow+=siren*pool(q-vec2(-8.93,3.45),vec2(3.46,4.41));
		}
	}
	if(OUTPUT_IS_SRGB){
		stone=pow(max(vec3(0.),stone),vec3(.686));
		glow=pow(max(vec3(0.),glow),vec3(.75))*.84;
	}
	ALBEDO=stone;
	EMISSION=glow;
	ROUGHNESS=rough;
	SPECULAR=.243;
}

