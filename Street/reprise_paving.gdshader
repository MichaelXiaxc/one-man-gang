shader_type spatial;
render_mode diffuse_burley;

// Continuous world coordinates keep the planks aligned across ramps and
// separate meshes. The only raised faces are those cut by the stage plan.
uniform int chapter;
uniform float clock_time;
uniform float warning;
varying vec3 world;
varying float flank;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	flank=1.-step(.70,NORMAL.y);
}
float hash2(vec2 p){
	vec3 f=fract(p.xyx*vec3(.1235,.1167,.1387));
	f+=dot(f,f.zyx+23.923);
	return fract((f.x+f.y)*f.z);
}
float cloud(vec2 p){
	vec2 a=floor(p);
	vec2 b=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash2(a),hash2(a+vec2(1,0)),b.x),mix(hash2(a+vec2(0,1)),hash2(a+1.),b.x),b.y);
}
float edge(float f){
	float w=max(.0035,.61*fwidth(f));
	return 1.-smoothstep(-w,w,f);
}
float rule(float d,float w){return edge(abs(d)-w);}
float box(vec2 p,vec2 ext){
	vec2 d=abs(p)-ext;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),.0);
}
float joint(vec2 p){
	vec2 d=.5-abs(fract(p)-.5);
	return min(d.x,d.y);
}
float wash(vec2 p,vec2 size){
	vec2 q=p/size;
	return 1./(1.+2.*dot(q,q));
}
float bead(vec2 p,vec2 size){
	vec2 d=p/size;
	return edge(dot(d,d)-1.);
}
float timber(vec2 p,float split,float grain){
	vec2 uv=p;
	uv.x+=hash2(vec2(.23,floor(uv.y)));
	float a=hash2(floor(uv));
	float b=cloud(uv*vec2(.958,7.3)+.22*grain);
	float stroke=.52+.48*sin(uv.y*53.5+3.86*b+2.22*a+.9*sin(uv.x*2.));
	float seam=joint(uv);
	return (.614+.282*a+.122*b+.074*stroke+.067*grain)*(.68+.32*smoothstep(.0,split,seam));
}

vec3 banquet(vec2 p,float grain,float wear,inout vec3 lamp,inout float rough){
	// Mirrored cuts in alternating strips of rosewood parquet.
	vec2 u=p+vec2(.485,.14);
	float sign_x=2.*mod(floor(u.x/1.128),2.)-1.;
	vec2 wood=vec2(u.x/1.128,(u.y+sign_x*u.x*.683)*2.89);
	vec3 c=vec3(.533,.192,.088)*timber(wood,.025,grain);
	vec2 q=p-vec2(-.266,8.93);
	float arch=length(q*vec2(.407,1.));
	float petal=.5+.5*cos(48.*atan(q.y,q.x*.407+.0001));
	c=mix(c,vec3(.219,.028,.046),rule(arch-4.041,.177));
	c=mix(c,vec3(.841,.437,.139),max(rule(arch-4.203,.033),rule(arch-3.852,.033)));
	c+=vec3(.157,.051,.023)*rule(arch-(4.+petal*.113),.043);
	float dish=box(p-vec2(-2.175,-2.405),vec2(7.425,2.825));
	c=mix(c,vec3(.227,.029,.046),rule(dish-.105,.115));
	c=mix(c,vec3(.568,.286,.094),rule(dish-.201,.027));
	if(world.y>.002){
		vec2 panel=fract((p+1.35)*vec2(1.44,1.75))-.5;
		float flower=length(panel)-.14-.042*cos(5.*atan(panel.y,panel.x+.0001));
		vec3 rug=mix(vec3(.312,.016,.061),vec3(.526,.063,.092),wear);
		rug+=vec3(.135,.050,.017)*edge(flower);
		rug+=vec3(.158,.055,.021)*bead(panel,vec2(.043));
		rug*=.924+.107*grain;
		float rail=min(abs(p.y+7.206),abs(p.y+5.461));
		float box_a=box(p-vec2(-3.72,-3.975),vec2(2.515,1.077));
		float box_b=box(p-vec2(2.5,-3.65),vec2(1.221,.779));
		rug=mix(rug,vec3(.842,.489,.156),max(rule(rail,.031),rule(min(abs(box_a),abs(box_b)),.031)));
		c=mix(c,rug,smoothstep(.0,.055,world.y));
	}
	lamp+=vec3(.096,.031,.011)*exp(-max(.0,dish)*1.6);
	rough=.467+.106*wear;
	return c;
}

vec3 mill(vec2 p,float grain,float wear,inout vec3 lamp,inout float rough){
	vec2 v=p-vec2(.0,-.40);
	float ring=length(v)-5.25;
	float angle=atan(v.y,v.x+.0001);
	vec2 uv=abs(v.x)>abs(v.y)?p:p.yx;
	uv+=vec2(.572,-.351);
	vec3 c=vec3(.318,.141,.067)*timber(uv*vec2(.43,2.071),.041,grain);
	float caulk=joint(uv*vec2(.43,2.071));
	c+=.031*rule(caulk-.057,.013);
	vec2 peg=vec2(fract(uv.x/1.367)-.5,abs(fract(uv.y*2.071)-.5)-.311);
	c*=1.-.34*bead(peg,vec2(.025,.068));
	float slice=fract(angle*15.2789)-.5;
	vec3 cap=mix(vec3(.127,.049,.032),vec3(.223,.093,.051),wear);
	c=mix(c,cap,edge(ring-.421));
	c=mix(c,vec3(.627,.291,.057),max(rule(ring-.053,.042),rule(ring-.441,.032)));
	c=mix(c,vec3(.286,.074,.022),edge(ring-.38)*rule(abs(slice)-.49,.03));
	c+=vec3(.383,.185,.051)*bead(vec2(slice,ring-.243),vec2(.105,.046));
	float spray=exp(-max(.0,ring)*2.3)*wear;
	lamp+=vec3(.012,.103,.124)*spray;
	lamp+=vec3(.146,.045,.011)*wash(p-vec2(-10.04,-3.617),vec2(2.24,2.72));
	rough=.508-.264*spray;
	return c;
}

vec3 alley(vec2 p,float grain,float wear,inout vec3 lamp,inout float rough){
	vec2 q=p-vec2(1.6,-1.86);
	vec2 uv=q*vec2(1.451,2.213)+.5;
	uv.x+=.5*mod(floor(uv.y),2.);
	float seam=joint(uv);
	float stone=hash2(floor(uv));
	vec3 c=mix(vec3(.079,.132,.146),vec3(.198,.257,.288),stone*.529+wear*.471);
	c*=.574+.426*smoothstep(.0,.033,seam);
	c+=.022*rule(seam-.046,.019);
	float square=box(q,vec2(1.187,1.137));
	vec3 slate=vec3(.082,.112,.142)*(.874+.342*wear+.158*grain);
	c=mix(c,slate,edge(square));
	c=mix(c,vec3(.266,.143,.071),rule(square,.031));
	vec2 lip=abs(q)-vec2(1.081,1.037);
	c+=vec3(.348,.174,.037)*bead(lip,vec2(.041));
	float wet=smoothstep(.492,.769,wear*.71+cloud(p*2.39)*.29);
	// The cool side alley is paved in seconds from the kiln.
	if(p.x< -6.6){
		vec2 patch_uv=p-vec2(-9.684,.643);
		float yard=box(patch_uv,vec2(2.623,3.214));
		vec2 t=fract(patch_uv*1.337)-.5;
		float petals=max(rule(length(abs(t)-vec2(.5,.0))-.382,.044),
			rule(length(abs(t)-vec2(.0,.5))-.382,.044));
		vec3 inlay=mix(vec3(.086,.154,.151),vec3(.199,.316,.299),petals);
		inlay*=.72+.294*stone;
		inlay*=.813+.192*smoothstep(.0,.027,min(.5-abs(t.x),.5-abs(t.y)));
		c=mix(c,inlay,(1.-smoothstep(-.21,.037,yard))*.753);
		c=mix(c,vec3(.211,.333,.334),rule(yard-.032,.04));
	}
	float heat=wash(p-vec2(-4.91,-3.054),vec2(2.406,2.64));
	heat+=wash(p-vec2(-9.623,-3.047),vec2(2.937,4.3));
	float glaze=wash(p-vec2(7.204,-2.476),vec2(3.273,3.136));
	lamp+=vec3(.328,.067,.006)*heat*(.86+.11*sin(4.1*clock_time)+.03*sin(8.331*clock_time));
	lamp+=vec3(.007,.144,.183)*glaze;
	c*=.915+grain*.116-.154*wet;
	rough=.726-.432*wet;
	return c;
}

vec3 studio(vec2 p,float grain,float wear,inout vec3 lamp,inout float rough){
	vec2 uv=p*vec2(.347,2.946);
	vec3 c=vec3(.124,.062,.107)*timber(uv,.023,grain);
	float arc=length((p-vec2(-1.34,-3.903))*vec2(.514,1.));
	c*=.69+.31*smoothstep(-.5,.5,9.26-arc);
	c=mix(c,vec3(.339,.148,.051),max(rule(arc-9.043,.029),rule(arc-9.262,.023)));
	float perforation=abs(fract(atan(p.y+3.903,p.x+1.34)*33.42)-.5);
	c+=vec3(.202,.093,.026)*rule(arc-9.152,.046)*step(.241,perforation);
	float track=box(p-vec2(0.,-4.368),vec2(10.52,.671));
	vec3 amber=vec3(.438,.186,.057)*(.874+.238*wear+.094*grain);
	c=mix(c,amber,edge(track));
	c=mix(c,vec3(.658,.362,.112),rule(track-.047,.025));
	c=mix(c,vec3(.276,.076,.084),rule(p.y+3.147,.363));
	c*=.741+.259*wash(p+vec2(.41,2.706),vec2(9.23,6.162));
	float cool=box(p-vec2(-7.45,1.16),vec2(2.65,1.28));
	c=mix(c,vec3(.029,.046,.087)*(.733+.411*grain),1.-smoothstep(.0,.14,cool));
	lamp+=vec3(.068,.005,.034)*exp(-max(.0,12.61-abs(p.x))*1.37);
	rough=.482;
	return c;
}

vec3 bank(vec2 p,float grain,float wear,inout vec3 lamp,inout float rough){
	vec2 uv=vec2(p.x+p.y,p.y-p.x)*.786;
	float h=hash2(floor(uv));
	float seam=joint(uv);
	vec3 marble=mix(vec3(.084,.178,.153),vec3(.195,.369,.318),.531*wear+.469*h);
	float vein=sin(p.x*2.761+p.y*4.12+4.79*wear+.641*cloud(p*6.1));
	marble+=.041*smoothstep(.87,1.,vein);
	marble*=.42+.29*smoothstep(.0,.02,seam);
	float intaglio=length(vec2(.5)-abs(fract(uv)-.5));
	marble=mix(marble,vec3(.034,.068,.081),edge(intaglio-.104));
	marble+=vec3(.347,.191,.056)*rule(intaglio-.091,.013);
	float left=box(p-vec2(-5.5,-.50),vec2(2.5,3.5));
	float right=box(p-vec2(3.5,-.75),vec2(4.5,4.25));
	float edge_dist=min(left,right);
	vec3 mint=vec3(.132,.387,.326);
	vec3 c=mix(marble,vec3(.019,.057,.066),edge(edge_dist-.292));
	c=mix(c,vec3(.682,.329,.084),max(rule(edge_dist-.284,.022),rule(edge_dist-.07,.044)));
	c=mix(c,vec3(.441,.261,.093),rule(p.y-7.316,.021));
	lamp+=mint*exp(-abs(edge_dist)*2.452)*.333;
	if(world.y<-.91){
		vec2 bed=p*1.733;
		c=vec3(.007,.048,.069)*(.47+.52*smoothstep(.004,.043,joint(bed)));
		lamp=vec3(.002,.033,.046)*(.26+.52*grain);
	}
	rough=.344+.118*wear;
	return c;
}

vec3 hotel(vec2 p,float grain,float wear,inout vec3 lamp,inout float rough){
	vec2 plank=vec2(p.x+p.y,p.y-p.x);
	vec3 c=vec3(.568,.274,.103)*timber(plank*vec2(.481,2.771),.032,grain);
	vec2 q=p-vec2(-.163,-.347);
	float carpet=box(q,vec2(9.565,3.037))-.763;
	// The velvet is pieced together like the train of a peacock.
	vec2 fan=q-vec2(.931,3.355);
	fan.x*=.615;
	float reach=length(fan);
	float plume=.5+.5*cos(31.*atan(fan.y,fan.x+.0001));
	vec2 f=q*vec2(.726,1.502);
	f.x+=.5*mod(floor(f.y),2.);
	vec2 scale=fract(f)-vec2(.5,.05);
	float cut=length(scale*vec2(1.,.389));
	vec3 wool=mix(vec3(.014,.078,.106),vec3(.016,.182,.165),.73*wear+.27*grain);
	wool+=vec3(.029,.047,.024)*rule(cut-.35,.016);
	wool+=vec3(.011,.024,.021)*edge(cut-.348);
	wool+=vec3(.026,.041,.027)*plume*edge(reach-5.116-.443*plume);
	wool+=vec3(.079,.062,.026)*rule(reach-5.116-.443*plume,.047);
	wool+=vec3(.121,.088,.033)*edge(reach-4.589)*edge(4.31-reach)*smoothstep(.892,.924,plume);
	wool+=vec3(.033,.019,.007)*edge(reach-3.517-.109*plume);
	c=mix(c,wool,edge(carpet));
	c=mix(c,vec3(.253,.044,.041),rule(carpet+.11,.184));
	c=mix(c,vec3(.682,.389,.121),max(rule(carpet-.056,.023),rule(carpet+.283,.026)));
	float weave=.858+.142*grain;
	c*=weave;
	lamp+=vec3(.176,.052,.015)*wash(p-vec2(-2.706,-5.87),vec2(6.341,1.772));
	rough=.671-.206*smoothstep(.0,.053,carpet);
	return c;
}

vec3 drydock(vec2 p,float grain,float wear,inout vec3 lamp,inout float rough){
	vec2 uv=p*vec2(2.136,.431);
	float slot=box(p-vec2(.35,.0),vec2(8.35,2.12));
	vec3 c=vec3(.174,.139,.169)*timber(uv.yx,.041,grain);
	float ice=cloud(p*3.427);
	float snow=smoothstep(.369,.733,wear*.583+.321*ice+.061*grain);
	float dock_traffic=exp(-3.36*pow(abs(abs(p.y)-2.76),2.)-.53*max(.0,abs(p.x-.35)-8.35));
	snow*=1.-.612*dock_traffic;
	float crust=1.-smoothstep(.0,.269,slot+wear*.17);
	c=mix(c,vec3(.449,.641,.854)*(.913+.151*grain),max(crust,snow*.936));
	c=mix(c,vec3(.066,.083,.121),rule(slot-.117,.049));
	c=mix(c,vec3(.602,.247,.058),rule(slot-.081,.026));
	float iron=rule(abs(p.y)-2.89,.04)*step(abs(p.x-.35),8.35);
	c=mix(c,vec3(.062,.092,.135),iron);
	c+=vec3(.532,.304,.112)*bead(vec2(fract(p.x*1.35)-.5,abs(p.y)-2.89),vec2(.061,.044));
	lamp+=vec3(.033,.061,.148)*crust;
	lamp+=vec3(.104,.048,.011)*(wash(p-vec2(-2.85,-3.37),vec2(4.12,1.713))+wash(p-vec2(5.31,3.665),vec2(3.134,1.367)));
	rough=.544+.213*snow;
	return c;
}

vec3 forum(vec2 p,float grain,float wear,inout vec3 lamp,inout float rough){
	vec2 uv=p*vec2(.541,.852);
	uv.x+=mod(floor(uv.y),2.)*.5;
	float h=hash2(floor(uv));
	float cut=joint(uv);
	vec3 slate=mix(vec3(.035,.081,.119),vec3(.096,.159,.184),.47*h+.53*wear);
	slate*=.577+.419*smoothstep(.0,.021,cut);
	slate+=.017*rule(cut-.043,.015);
	// A quarter fan at each corner. The central lane stays free of
	// long straight inlays which could be read as a physical curb.
	vec2 rel=p-vec2(-.05,-.382);
	vec2 inset=vec2(12.598,7.047)-abs(rel);
	vec2 motif=p*vec2(.802,1.412);
	motif.x+=.5*mod(floor(motif.y),2.);
	vec2 cell=fract(motif)-vec2(.5,.061);
	float shell=length(cell*vec2(1.,.423));
	float band=max(rule(shell-.417,.018),rule(shell-.34,.014));
	float outer=min(inset.x,inset.y);
	float wall=1.-smoothstep(1.227,2.821,outer);
	vec3 c=mix(slate,slate*vec3(.59,.871,.947),wall)+vec3(.019,.057,.061)*band*wall;
	float theta=atan(inset.y,inset.x+.00001);
	float rib=.5+.5*cos(theta*19.);
	float fan=length(inset*vec2(.726,1.));
	float panel=edge(fan-3.214-.119*rib);
	c+=vec3(.052,.039,.021)*(rule(fan-3.141-.119*rib,.041)+panel*pow(rib,11.));
	c+=vec3(.061,.027,.003)*rule(fan-2.536-.396*rib,.038);
	c=mix(c,vec3(.255,.034,.039),rule(outer-.31,.127));
	c=mix(c,vec3(.589,.237,.067),max(rule(outer-.42,.024),rule(outer-.191,.027)));
	float well=box(p-vec2(2.30,-.195),vec2(1.28,.735));
	float shaft=box(p-vec2(11.035,-1.10),vec2(.885,.970));
	c*=.623+.377*smoothstep(.0,.77,min(well,shaft));
	lamp+=vec3(.115,.026,.011)*wash(p-vec2(-9.76,-5.217),vec2(4.317,2.582));
	lamp+=vec3(.146,.027,.005)*wash(p-vec2(7.613,-5.224),vec2(4.957,3.99));
	if(world.y<-.481){
		c=vec3(.014,.021,.044)*(.55+.45*wear);
		lamp=vec3(.024,.044,.051)*(.389+.43*grain);
	}
	rough=.556;
	return c;
}

void fragment(){
	vec2 p=world.xz;
	float grain=hash2(floor(p*109.31));
	float wear=cloud(p*.751);
	vec3 c=vec3(.19,.23,.18);
	vec3 lamp=vec3(0.);
	float rough=.571;
	if(flank>.5){
		c=vec3(.041,.034,.073)*(.816+.266*wear);
		if(chapter==49)c=vec3(.29,.024,.052);
		if(chapter==53){
			vec2 tile=vec2((p.x+p.y)*1.93,(world.y+.135)*3.59);
			c=vec3(.028,.178,.179)*(.47+.49*smoothstep(.002,.059,joint(tile)));
			c=mix(c,vec3(.702,.576,.324),rule(world.y+.135,.027));
		}
		if(chapter==56)c=vec3(.218,.033,.029);
		if(chapter!=53)c=mix(c,vec3(.241,.109,.037),rule(world.y+.076,.017));
	}else{
		if(chapter==49)c=banquet(p,grain,wear,lamp,rough);
		if(chapter==50)c=mill(p,grain,wear,lamp,rough);
		if(chapter==51)c=alley(p,grain,wear,lamp,rough);
		if(chapter==52)c=studio(p,grain,wear,lamp,rough);
		if(chapter==53)c=bank(p,grain,wear,lamp,rough);
		if(chapter==54)c=hotel(p,grain,wear,lamp,rough);
		if(chapter==55)c=drydock(p,grain,wear,lamp,rough);
		if(chapter==56)c=forum(p,grain,wear,lamp,rough);
		float rim=-box(p-vec2(-.05,.345),vec2(12.6,7.775));
		c*=.631+.369*smoothstep(.0,.883,rim);
		lamp+=vec3(.004,.079,.067)*wash(p-vec2(-8.276,6.237),vec2(1.641,1.221));
		if(warning>.1){
			vec3 siren=mix(vec3(.103,.002,.011),vec3(.002,.021,.116),.5+.5*sin(clock_time*12.));
			lamp+=siren*wash(p-vec2(-9.1,3.62),vec2(3.781,4.512));
		}
	}
	if(OUTPUT_IS_SRGB){
		c=pow(max(vec3(0.),c),vec3(.675));
		lamp=pow(max(vec3(0.),lamp),vec3(.72))*.889;
	}
	ALBEDO=c;
	EMISSION=lamp;
	ROUGHNESS=rough;
	SPECULAR=.234;
}

