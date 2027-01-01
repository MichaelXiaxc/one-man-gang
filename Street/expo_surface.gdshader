shader_type spatial;
render_mode diffuse_burley;

uniform int chapter = 17;
uniform float clock_time;
uniform float warning;
uniform bool outside = false;
uniform vec3 primary : source_color;
uniform vec3 secondary : source_color;
uniform vec3 trim : source_color;
varying vec2 p;
varying float level_y;

void vertex(){
	vec3 point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	p=point.xz;
	level_y=point.y;
}

float hash(vec2 a){
	vec3 k=fract(a.xyx*vec3(.1195,.1815,.1321));
	k+=dot(k,k.zxy+19.19);
	return fract((k.x+k.y)*k.z);
}
float noise2(vec2 a){
	vec2 b=floor(a);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(a));
	return mix(mix(hash(b),hash(b+vec2(1.,0.)),f.x),
		mix(hash(b+vec2(0.,1.)),hash(b+vec2(1.)),f.x),f.y);
}
float tile_edge(vec2 a){
	vec2 d=.5-abs(fract(a)-.5);
	return min(d.x,d.y);
}
float box(vec2 a,vec2 size){
	vec2 d=abs(a)-size;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.);
}
float mask(float d){
	float width=max(.005,fwidth(d)*.55);
	return 1.-smoothstep(-width,width,d);
}
float stroke(float d,float radius){ return mask(abs(d)-radius); }
float disc(vec2 c,float r){return mask(length(c)-r);}
float oval(vec2 c,vec2 r){return mask(length(c/r)-1.);}
float pool(vec2 a,vec2 r){
	vec2 d=a/r;
	return 1./(1.+dot(d,d)*1.7);
}
float seg(vec2 p0,vec2 a,vec2 b){
	vec2 v=p0-a;
	vec2 ab=b-a;
	return length(v-ab*clamp(dot(v,ab)/dot(ab,ab),0.,1.));
}
float star(vec2 a,float r,float count,float dip){
	float angle=atan(a.x,-a.y+.00001);
	float t=6.2831853/count;
	float f=mod(angle+.5*t,t)-.5*t;
	vec2 b=length(a)*vec2(cos(f),abs(sin(f)));
	vec2 w=vec2(-1.+dip*cos(.5*t),dip*sin(.5*t));
	return dot(b-vec2(r,0.),normalize(vec2(w.y,-w.x)));
}

// The scarf and crossed hockey sticks are dyed below the ice surface.
vec3 crest(vec2 pos,vec3 ice){
	vec2 a=vec2(abs(pos.x),pos.y);
	vec3 ink=vec3(.023,.105,.235);
	vec3 white=vec3(.83,.96,1.);
	vec3 ruby=vec3(.75,.055,.096);
	vec3 saffron=vec3(.98,.53,.035);
	float stick=min(seg(pos,vec2(-1.04,-.71),vec2(.82,.81)),seg(pos,vec2(1.04,-.71),vec2(-.82,.81)));
	stick=min(stick,seg(a,vec2(.82,.81),vec2(1.16,.79)));
	vec3 c=mix(ice,ink,mask(stick-.091));
	c=mix(c,saffron,mask(stick-.044));
	c=mix(c,white,oval(a-vec2(0.,-.09),vec2(.89,.91)));
	c=mix(c,ink,oval(a-vec2(0.,-.09),vec2(.824,.84)));
	float cheek=oval(a-vec2(.24,-.058),vec2(.398,.505));
	c=mix(c,white,max(cheek,oval(a-vec2(0.,.16),vec2(.62,.331))));
	c=mix(c,ink,oval(a-vec2(.265,-.105),vec2(.073,.133)));
	c=mix(c,white,disc(a-vec2(.285,-.156),.028));
	c=mix(c,saffron,mask(a.x*.79+abs(a.y-.125)-.145));
	c=mix(c,ruby,mask(box(vec2(a.x,a.y-.58+.21*a.x*a.x),vec2(.79,.147))-.037));
	c=mix(c,white,stroke(a.x-.56,.052)*stroke(a.y-.51,.162));
	c=mix(c,ruby,mask(seg(pos,vec2(.45,.6),vec2(.27,1.03))-.127));
	c=mix(c,white,stroke(a.y-.882,.042)*mask(seg(pos,vec2(.45,.6),vec2(.27,1.03))-.13));
	c=mix(c,saffron,mask(star(pos+vec2(0.,.78),.215,5.,.53)));
	return c;
}

vec3 arena(vec2 a,float grain,float cloud,inout vec3 light,inout float rough){
	float edge=box(a,vec2(8.4,4.7))-.3;
	vec2 joints=(a+vec2(.2,.11))*vec2(1.09,1.09);
	vec3 rubber=secondary*(.79+.16*hash(floor(joints))+.19*grain);
	rubber*=.69+.31*smoothstep(.001,.027,tile_edge(joints));
	rubber+=vec3(.015,.024,.067)*smoothstep(1.,2.,edge);
	rubber=mix(rubber,vec3(.68,.82,.88),stroke(edge-.26,.029)*.63);
	rubber=mix(rubber,vec3(.042,.20,.41),stroke(edge-.127,.105));
	rubber=mix(rubber,trim,stroke(edge-.049,.046));
	float grips=stroke(edge-.57,.145)*stroke(fract((a.x+a.y)*2.47)-.5,.16);
	rubber=mix(rubber,vec3(.27,.53,.67),grips*.24);
	// Alternating resurfacer passes and a lightly frosted edge.
	vec2 q=abs(a);
	vec3 ice=primary*(.876+.105*cloud+.074*grain+.041*cos(a.x*3.8));
	ice+=vec3(.096,.08,.093)*smoothstep(-.39,.06,edge);
	vec3 red=vec3(.71,.055,.103);
	vec3 blue=vec3(.023,.27,.63);
	float rings=length(q-vec2(5.29,2.68));
	vec2 emblem=a-vec2(0.,1.88);
	float circle=length(emblem);
	float lines=max(stroke(q.x-2.87,.075),stroke(circle-1.54,.054));
	ice=mix(ice,blue,lines*.72);
	float centre=stroke(a.x,.099)*step(1.54,circle);
	centre*=1.-.58*step(.52,fract((a.y+a.x)*3.2));
	lines=max(max(stroke(q.x-7.56,.035),centre),stroke(rings-1.205,.039));
	lines=max(lines,max(mask(rings-.158),disc(q-vec2(2.25,2.68),.124)));
	vec2 gate=abs(q-vec2(5.29,2.68));
	lines=max(lines,stroke(gate.x-.232,.032)*step(gate.y,.36));
	lines=max(lines,stroke(gate.y-.35,.026)*step(.223,gate.x)*step(gate.x,.52));
	lines=max(lines,stroke(gate.y-.18,.035)*step(1.2,gate.x)*step(gate.x,1.42));
	ice=mix(ice,red,lines*.74);
	float goal=length(vec2(max(7.56-q.x,0.),q.y))-.98;
	float mouth=step(q.x,7.572);
	ice=mix(ice,blue,mask(goal)*mouth*.34);
	ice=mix(ice,red,stroke(goal,.042)*mouth*.78);
	ice=mix(ice,crest(emblem*vec2(.934,.86),ice),.82);
	float blade=length(a-vec2(1.12,2.12));
	float chop=length(a+vec2(1.78,.17));
	float scrape=(stroke(blade-4.159,.014)+stroke(blade-4.29,.018))*pool(a-vec2(3.2,-1.3),vec2(7.,1.5));
	scrape+=(stroke(chop-3.83,.013)+stroke(chop-3.588,.021))*pool(a-vec2(-3.12,3.51),vec2(5.,1.2));
	float frost=noise2(a*vec2(9.1,2.3));
	ice=mix(ice,vec3(.94,.98,1.),clamp(scrape*.56*frost+.03*cloud,0.,1.));
	float fill=mask(edge);
	float lamp=noise2(a*vec2(1.23,15.)+cloud*.7);
	float flash=.025+.025*sin(clock_time*.64);
	light+=vec3(.32,.62,.81)*fill*(lamp*.126+flash)*pool(a,vec2(7.,5.));
	light+=vec3(.28,.63,.95)*fill*stroke(q.y-3.82,.171)*(.075+.088*lamp)*step(.27,fract(a.x*.578));
	rough=mix(.84,.31+.15*frost,fill);
	return mix(rubber,ice,fill);
}

vec3 big_top(vec2 a,float grain,float cloud,inout vec3 light,inout float rough){
	vec2 q=(a-vec2(-.25,.31))*vec2(.854,1.);
	float r=length(q);
	float angle=atan(q.y,q.x+.00001);
	vec2 boards=a*vec2(.36,2.06);
	boards.x+=hash(vec2(floor(boards.y),1.));
	float slat=hash(floor(boards));
	float grain_wood=noise2(a*vec2(.7,15.)+slat*3.);
	vec3 floorboard=mix(vec3(.219,.055,.031),vec3(.49,.166,.071),.42*grain_wood+.49*slat);
	floorboard*=.62+.38*smoothstep(0.,.029,tile_edge(boards));
	float rays=step(.5,fract(angle*4.45634));
	float flake=noise2(a*vec2(3.3,5.1)+cloud*1.15);
	float chips=hash(floor(vec2(a.x*18.+a.y*11.,a.y*27.)));
	vec3 sand=primary*(.71+.17*cloud+.14*flake+.184*grain+.108*chips);
	sand*=.915+.085*rays;
	float drift=noise2(a*vec2(1.73,1.28)+flake*.56);
	sand+=vec3(.09,.054,.015)*step(.825,chips)*smoothstep(.42,.65,drift);
	vec3 field=mix(floorboard,sand,mask(r-6.94+.12*(drift-.5)));
	vec3 red=vec3(.51,.026,.055);
	vec3 blue=vec3(.024,.095,.181);
	vec3 ivory=vec3(.924,.67,.352);
	float sections=fract((angle+.04)*7.0028);
	vec3 stripe=mix(red,ivory,step(.47,sections));
	field=mix(field,blue,stroke(r-6.81,.302));
	field=mix(field,stripe,stroke(r-6.81,.177));
	field=mix(field,trim,max(stroke(r-6.52,.041),stroke(r-7.092,.049)));
	field=mix(field,red*.74,stroke(r-6.28,.034)*.86);
	field=mix(field,ivory,stroke(r-6.07,.024)*.81);
	// Worn gilding at centre, brushed over the sawdust at each performance.
	vec2 logo=(a-vec2(-.143,2.42))*vec2(.924,.941);
	float emblem=star(logo,2.22,5.,.489);
	vec3 gold=mix(vec3(.98,.49,.063),ivory,.28+.59*step(.5,fract(atan(logo.x,-logo.y+.001)*.795775)));
	float wear=.69+.18*cloud+.119*grain;
	field=mix(field,red,mask(emblem-.19)*wear);
	field=mix(field,ivory,mask(emblem-.117)*wear);
	field=mix(field,blue,mask(emblem-.048)*wear);
	field=mix(field,gold,mask(emblem+.061)*wear);
	field=mix(field,red,mask(star(logo,.62,5.,.51))*.82);
	float stars=star(vec2(abs(logo.x)-2.811,logo.y-.28),.558,5.,.48);
	stars=min(stars,star(vec2(abs(logo.x)-3.831,logo.y+.438),.317,5.,.54));
	field=mix(field,red,mask(stars-.046)*.92);
	field=mix(field,ivory,mask(stars+.024)*.92);
	float spot=pool(q-vec2(1.7*sin(clock_time*.6),-2.38),vec2(2.6,2.2));
	light+=spot*vec3(.091,.046,.014);
	rough=.85;
	return field*(.94+.12*grain);
}

// Sun on poured concrete. The skimming wind breaks up reflected colour
// in the puddles. Waterproof joints, patched cracks and thin tide marks.
vec3 laundry(vec2 a,float grain,float cloud,inout vec3 light,inout float rough){
	vec2 grid=(a+vec2(.29,.37))/vec2(2.79,2.68);
	float slab=hash(floor(grid));
	float pits=noise2(a*3.61+cloud*1.41);
	float grit=noise2(a*vec2(5.1,11.));
	vec3 c=mix(primary,secondary,.16+.72*slab);
	c*=.75+.19*cloud+.149*grain+.091*pits+.064*grit;
	float joint=tile_edge(grid);
	c*=.64+.36*smoothstep(.001,.013,joint);
	c+=vec3(.043,.039,.042)*stroke(joint-.022,.003)*step(.39,pits);
	float wash=noise2(a*vec2(.34,.61)+cloud*.93);
	float run=wash*.77+pits*.121+grit*.068+grain*.046;
	run+=.133*pool(a-vec2(2.52,4.23),vec2(2.3,3.8));
	float pools=smoothstep(.573,.701,run);
	float fringe=smoothstep(.54,.621,run);
	float noise_wind=noise2(a*vec2(2.5,33.)+vec2(-clock_time*.35,0.)+pits*.71);
	c*=1.-.22*pools-.119*fringe;
	float west=pool(a-vec2(-8.74,-4.86),vec2(6.38,4.72));
	float east=pool(a-vec2(8.84,-2.13),vec2(3.78,7.6));
	float sky=pool(a-vec2(0.,.77),vec2(6.91,6.34));
	vec3 cool=vec3(.019,.092,.243);
	vec3 hot=vec3(.312,.078,.029);
	light+=mix(cool,hot,.36+.47*west)*pools*(.58+noise_wind*.677);
	light+=vec3(.012,.047,.17)*pools*sky;
	float windows=step(.55,hash(floor(a*vec2(1.96,2.251))));
	windows*=mask(box(fract(a*vec2(1.96,2.251)+noise_wind*.087)-.5,vec2(.24,.31)));
	light+=vec3(.117,.059,.028)*windows*noise_wind*pools*west;
	light+=vec3(.34,.107,.031)*west*(.17+.57*pools);
	light+=vec3(.015,.151,.18)*east*(.072+.39*pools);
	light+=vec3(.083,.114,.157)*stroke(run-.618,.002)*(.29+.54*noise_wind);
	light+=vec3(.047,.077,.126)*pools*smoothstep(.72,.94,noise_wind);
	rough=mix(.88,.177,pools);
	return c;
}

// Orthographic projection of the ground floor, eleven metres below the
// washing lines. Passing cabs and tail lights fit in the side alleys.
vec3 city(vec2 a){
	float z=a.y+8.74;
	float dusk=1.-smoothstep(-10.82,-7.11,z);
	float horizon=smoothstep(.27,.85,dusk);
	vec3 c=mix(vec3(.006,.012,.047),vec3(.185,.075,.163),horizon);
	vec2 sun=vec2(a.x-3.621,(z+9.96)*.788);
	float clouds=noise2(vec2(a.x*.45,z*3.6));
	c+=vec3(.578,.206,.05)*pool(sun,vec2(4.4,1.62))*(.9+.176*clouds);
	c+=vec3(1.,.59,.19)*disc(sun,.524);
	c+=.122*vec3(.731,.236,.163)*smoothstep(.48,.8,clouds)*horizon;
	float west=.051+abs(hash(floor(vec2(a.x*1.48,.0)))-.5)*1.882;
	c=mix(c,vec3(.117,.058,.145)*.747,mask(-z-9.217-west)*step(z,-7.411)*.91);
	float lane=abs(a.x)-13.642;
	float lit=(1.-smoothstep(.35,1.16,abs(lane)))*smoothstep(-8.04,-6.77,z);
	c+=vec3(.047,.063,.116)*lit;
	for(int i=0;i<2;i++){
		float s=i==0 ? -1. : 1.;
		float direction=s*sign(a.x);
		float f=fract((z-clock_time*direction*(2.71+float(i)*1.07)+7.*s+5.*sign(a.x))/5.86);
		vec2 cab=vec2(lane-s*.314,(f-.5)*5.86);
		vec3 tint=i==0 ? vec3(.158,.139,.097) : vec3(.067,.039,.086);
		c=mix(c,tint,mask(box(cab,vec2(.208,.431))-.045)*.7*lit);
		for(int j=0;j<2;j++){
			vec2 p0=cab+vec2((float(j)-.5)*.296,0.);
			c+=vec3(.256,.069,.019)*lit*pool(p0-vec2(0.,-.402*direction),vec2(.098,.176));
			c+=vec3(.19,.212,.244)*lit*pool(p0-vec2(0.,.439*direction),vec2(.09,.257));
		}
	}
	return c;
}

// Hand-set firebrick, charcoal smears and specks of spilled slip.
vec3 stoneware(vec2 a,float grain,float cloud,inout vec3 light,inout float rough){
	vec2 q=a+vec2(.047,.331);
	vec2 grid=vec2(q.x*1.047,q.y*1.923);
	grid.x+=.5*mod(floor(grid.y),2.);
	float variation=hash(floor(grid));
	float kiln=pool(a-vec2(10.752,-4.886),vec2(2.6,3.442));
	float studio=pool(a-vec2(-9.64,-3.527),vec2(4.26,3.744));
	vec2 d=.5-abs(fract(grid)-.5);
	float gap=min(d.x,.56*d.y);
	float chip=noise2(a*12.9);
	float soot=noise2(a*vec2(.692,1.342)+cloud);
	float ash=noise2(a*vec2(2.15,3.09)+soot*1.15);
	float mortar=smoothstep(.001,.028,gap+.009*(chip-.731));
	vec3 c=mix(primary,secondary,variation*.77);
	vec3 clay=vec3(.197,.069,.049);
	c=mix(c,clay,.411*step(.781,variation));
	c*=.711+grain*.148+chip*.17+ash*.21;
	c*=.587+.413*mortar;
	c+=vec3(.031,.014,.006)*stroke(gap-.033,.002)*step(.5,chip);
	float charred=smoothstep(.212,.68,soot+.17*ash);
	c*=1.-kiln*(.24+.39*charred);
	c=mix(c,vec3(.307,.214,.149),.23*smoothstep(.459,.746,ash*.5+cloud*.5)*mortar);
	// Shallow wheel ruts and chalky deposits by the glazing bench.
	vec2 wheel=(a-vec2(-7.84,-3.433))*vec2(.891,1.);
	float track=stroke(length(wheel)-1.446,.047)+.69*stroke(length(wheel)-1.597,.025);
	vec2 slip=(a-vec2(-8.99,-3.592))*vec2(.45,.73);
	float spill=length(slip)-(.396+.37*ash+.103*chip);
	vec3 jade=vec3(.062,.285,.234);
	c=mix(c,jade,mask(spill)*.77*mortar);
	c=mix(c,vec3(.678,.472,.263),.328*track*ash);
	float flecks=step(.951,hash(floor(a*vec2(19.,21.))))*smoothstep(.327,.726,ash);
	c=mix(c,jade,flecks*studio);
	rough=.814-.52*mask(spill);
	light+=vec3(.17,.036,.007)*kiln*(.7+.107*sin(clock_time*4.1)+.076*sin(clock_time*7.9));
	light+=vec3(.011,.058,.069)*studio;
	return c;
}

// Four-colour screen printing below the playfield varnish. The crown
// and winged ball are a cabinet illustration, separate from the live ball.
float crown(vec2 q){
	float x=abs(q.x);
	float y=min(-1.32+x*1.31,.096-x*.821);
	return max(max(x-1.197+.239*q.y,y-q.y),q.y-.192);
}
vec3 arcade(vec2 a,float grain,float cloud,inout vec3 light,inout float rough){
	vec3 midnight=vec3(.021,.014,.058);
	vec3 rose=vec3(.586,.034,.174);
	vec3 gold=vec3(.81,.358,.054);
	vec3 cream=vec3(.881,.702,.429);
	vec3 blue=vec3(.016,.37,.468);
	vec2 q=(a-vec2(.671,-.217))*vec2(1.144,.985);
	float l=length(q);
	float theta=atan(q.x,q.y+.0001);
	float ray=smoothstep(.38,.57,fract(theta*3.183099));
	vec3 c=mix(primary,secondary,.21*ray+.291*cloud+.19);
	c=mix(c,midnight,.51*smoothstep(3.2,11.,l));
	vec2 dot_grid=a*7.71;
	dot_grid.x+=.5*mod(floor(dot_grid.y),2.);
	float dots=disc(fract(dot_grid)-.5,.247);
	c*=.861+.177*dots+.065*grain;
	// Colour sweeps from a rounded return lane into broad flying curls.
	vec2 wing=vec2(abs(q.x),q.y);
	float pin=wing.y+.066*wing.x*wing.x-.039*wing.x-.114;
	float stroke1=stroke(pin+.21,.201);
	float stroke2=stroke(pin-.397,.149)*step(wing.x,4.77);
	float stroke3=stroke(pin-.916,.09)*step(wing.x,4.07);
	c=mix(c,gold,.73*stroke1*step(wing.x,5.469));
	c=mix(c,rose,.82*stroke2);
	c=mix(c,blue,.87*stroke3);
	vec2 track=vec2(abs(a.x)-10.139,(a.y-.53)*.792);
	float radius=length(track);
	float shift=sin(clock_time*.752+theta)*.5+.5;
	float ink=max(stroke(radius-5.339,.106),stroke(radius-5.699,.055));
	c=mix(c,rose,.78*ink);
	c=mix(c,cream,stroke(radius-5.528,.029)*.64);
	c=mix(c,blue,stroke(radius-6.034,.096)*.91);
	light+=vec3(.078,.003,.062)*ink*(.6+.4*shift);
	float spiral=stroke(radius-4.985,.052);
	c=mix(c,gold,spiral*.86);
	float print=star(q,3.157,8.,.384);
	c=mix(c,cream,mask(print-.128)*.76);
	c=mix(c,rose,mask(print-.032));
	c=mix(c,midnight,disc(q,2.056));
	c=mix(c,blue,stroke(l-1.856,.083));
	c=mix(c,midnight,disc(q,1.617));
	float ball=disc(q,1.48);
	vec3 lacquer=mix(vec3(.037,.093,.209),vec3(.057,.489,.461),smoothstep(-1.04,1.31,-q.y-.48*q.x));
	lacquer+=vec3(.15,.073,.268)*stroke(q.y-.584+.146*q.x,.177);
	lacquer=mix(lacquer,cream,oval((q-vec2(-.692,-.739))*mat2(vec2(.8,-.6),vec2(.6,.8)),vec2(.396,.173)));
	lacquer+=cream*disc(q-vec2(-1.073,-.338),.115);
	c=mix(c,lacquer,ball*.872);
	c=mix(c,cream,stroke(l-1.49,.066));
	vec2 hat=q+vec2(.0,1.392);
	float shape=crown(hat);
	c=mix(c,midnight,mask(shape-.198));
	c=mix(c,cream,mask(shape-.098));
	c=mix(c,gold,mask(shape+.025));
	c=mix(c,rose,mask(max(abs(hat.x)-1.141,abs(hat.y-.04)-.084)));
	float jewel=abs(hat.x)+abs(hat.y+.399)*.792;
	c=mix(c,rose,mask(jewel-.286));
	float twinkles=star(wing-vec2(3.741,1.349),.574,4.,.32);
	twinkles=min(twinkles,star(wing-vec2(4.254,-2.865),.697,4.,.375));
	twinkles=min(twinkles,star(wing-vec2(3.127,1.836),.227,4.,.389));
	c=mix(c,cream,mask(twinkles)*.736);
	// Thin enamel pinstripes beside the rubber rails.
	float rails=abs(abs(a.x)-10.39);
	c=mix(c,rose,max(stroke(rails,.051),stroke(rails-.196,.022)));
	float arc=abs(a.y-7.831+.018*a.x*a.x);
	c=mix(c,gold,max(stroke(arc,.044),stroke(arc-.176,.024)));
	c=mix(c,mix(primary,secondary,.286),.201);
	light+=c*(.097+.034*grain);
	light+=vec3(.006,.052,.062)*pool(a-vec2(-5.67,1.2),vec2(3.5,5.7));
	light+=vec3(.068,.003,.046)*pool(a-vec2(8.64,3.09),vec2(3.18,5.91));
	rough=.389;
	return c;
}

// Floral encaustic tiles and hardwood edge strips on the mezzanine.
vec3 teahouse(vec2 a,float grain,float cloud,inout vec3 light,inout float rough){
	vec2 q=vec2(abs(a.x)-5.,a.y+.1);
	float border=min(q.x,7.59-q.x);
	vec2 grid=(q+vec2(.013,.187))/1.267;
	vec2 motif=abs(fract(grid)-.5);
	float x=motif.x;
	float y=motif.y;
	float seam=tile_edge(grid);
	float tile=hash(floor(grid));
	float grain_wood=noise2(a*vec2(14.,.83)+cloud*2.);
	vec3 red=vec3(.477,.111,.058);
	vec3 gold=vec3(.799,.396,.092);
	vec3 jade=vec3(.042,.223,.181);
	vec3 wood=vec3(.23,.061,.046)*(.83+.21*grain_wood);
	vec3 ivory=vec3(.811,.638,.393);
	vec3 c=mix(primary,ivory,.51+.26*tile);
	float leaf=length(motif-vec2(.485,.251));
	float tip=length(motif-vec2(.251,.485));
	float petal=length(motif-vec2(.325));
	float bead=length(motif-vec2(.484));
	float band=max(max(stroke(leaf-.146,.011),stroke(tip-.146,.011)),stroke(petal-.144,.011));
	c=mix(c,red,band*.381);
	c=mix(c,jade,mask(petal-.118)*.279);
	c=mix(c,jade,mask(bead-.094)*.89);
	c=mix(c,gold,mask(bead-.039)*.925);
	c*=.764+.23*smoothstep(.001,.019,seam);
	c*=.848+.093*grain+.072*cloud+.063*tile;
	float rim=mask(border-.599);
	c=mix(c,jade,rim*.944);
	c=mix(c,wood,mask(border-.304));
	c=mix(c,gold,max(stroke(border-.339,.023),stroke(border-.571,.019))*.868);
	vec2 trim_q=vec2(border-.454,(fract(a.y*2.1)-.5)*.479);
	float diamond=abs(trim_q.x)+abs(trim_q.y);
	c=mix(c,ivory,stroke(diamond-.091,.015)*.84);
	c=mix(c,wood,mask(abs(a.y-7.949)-.237));
	light+=vec3(.052,.022,.003)*pool(a-vec2(-8.53,-3.643),vec2(3.96,3.92));
	rough=.486;
	return c;
}
vec3 atrium(vec2 a,float grain,inout float rough){
	vec2 planks=a*vec2(1.857,.461);
	planks.y+=hash(vec2(floor(planks.x),1.31));
	float tile=hash(floor(planks));
	float maple=noise2(a*vec2(17.,.69)+tile);
	vec3 floorboard=mix(vec3(.102,.034,.021),vec3(.221,.086,.046),.52*maple+.429*tile);
	floorboard*=.73+.27*smoothstep(.001,.022,tile_edge(planks));
	vec2 q=a-vec2(.0,2.172);
	float r=length(q);
	float a0=atan(q.y,q.x+.0001);
	vec3 rug=vec3(.137,.016,.031);
	vec3 gilt=vec3(.386,.147,.021);
	rug=mix(rug,gilt,stroke(r-3.377,.043));
	rug=mix(rug,gilt,stroke(r-3.667,.067));
	rug=mix(rug,gilt,stroke(r-3.515+.058*cos(a0*32.),.021));
	rough=.714;
	return mix(floorboard,rug,mask(r-3.785))*(.922+.138*grain);
}

void fragment(){
	vec2 q=p-vec2(-.05,.345);
	vec2 inset=vec2(12.60,7.775)-abs(q);
	float edge=min(inset.x,inset.y);
	float t=clock_time;
	float grain=hash(floor(p*63.));
	float cloud=noise2(p*.43);
	vec3 base=primary;
	vec3 light=vec3(0.);
	float rough=.71;
	if(outside){
		base=vec3(.011,.018,.042)*(.55+cloud);
		light=secondary*.061*exp(-abs(edge)*1.1);
		if(chapter==19){base=vec3(.002,.003,.009);light=city(p);}
	}else{
		if(chapter==17) base=arena(p,grain,cloud,light,rough);
		else if(chapter==18) base=big_top(p,grain,cloud,light,rough);
		else if(chapter==19) base=laundry(p,grain,cloud,light,rough);
		else if(chapter==20) base=stoneware(p,grain,cloud,light,rough);
		else if(chapter==21) base=arcade(p,grain,cloud,light,rough);
		else if(chapter==22){
			if(level_y<-.11) base=atrium(p,grain,rough);
			else base=teahouse(p,grain,cloud,light,rough);
		}
		base*=.68+.32*smoothstep(.0,.85,edge);
		light+=vec3(.003,.116,.085)*pool(p-vec2(-8.25,6.22),vec2(2.,1.26));
		if(warning>.1){
			vec3 siren=mix(vec3(.078,.002,.013),vec3(.002,.025,.089),smoothstep(-.66,.66,-sin(t*12.)));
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
	SPECULAR=.23;
}

