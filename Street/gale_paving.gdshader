shader_type spatial;
render_mode diffuse_burley;
uniform int chapter;
uniform float clock_time;
uniform float warning;
varying vec2 street;
void vertex(){street=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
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

vec3 alley(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	vec2 cell=p*vec2(.712,1.411);
	cell.x+=.5*mod(floor(cell.y),2.);
	float h=hash(floor(cell));
	float cobble=rect((fract(cell)-.5)*vec2(1.404,.708),vec2(.619,.277))-.065;
	vec3 paving=mix(vec3(.041,.066,.113),vec3(.136,.154,.249),.417*h+.388*cloud+.172*fleck);
	paving*=.553+.447*edge(cobble);
	paving+=.019*line(cobble+.033,.01);
	float puddle=noise2(p*vec2(.38,.729))*.821+.179*noise2(p*1.81);
	float wet=smoothstep(.42,.618,puddle);
	float time=clock_time;
	vec2 drop=.623*p;
	float delay=hash(floor(drop)+.447);
	float phase=fract((.81+.329*delay)*time+hash(floor(drop))*7.92);
	vec2 center=.27+.46*vec2(hash(floor(drop)+1.31),hash(floor(drop)-9.74));
	float d=length(fract(drop)-center);
	float size=.204+.119*delay;
	float splash=(line(d-size*phase,.008)+.47*line(d-.783*size*phase,.006))*pow(1.-phase,1.69);
	splash*=.39+.61*delay;
	float chop=noise2(p*vec2(.65,12.87)-vec2(time*.774,.0));
	float ripple=chop*.23+splash*.225+.35*noise2(p*vec2(.62,2.15)-vec2(time*.541,.0));
	float streak=.36+.624*ripple;
	vec3 left=vec3(.012,.251,.243)*wash(p-vec2(-8.67+ripple,-3.99),vec2(2.9,6.76));
	vec3 right=vec3(.459,.073,.092)*wash(p-vec2(8.25+ripple,-3.56),vec2(2.77,7.26));
	float reflected=pow(max(.0,sin(p.x*2.63+ripple*2.)),2.);
	vec3 windows=vec3(.416,.117,.038)*wash(p-vec2(-.26,-6.87),vec2(8.77,3.63))*(.43+.57*reflected);
	lamp+=(left+right+windows)*streak*(.35+.87*wet);
	lamp+=vec3(.141,.19,.211)*(.28+.78*wet)*splash;
	float gutter=abs(p.y-4.78);
	float slots=tile(p*vec2(4.1,0.)+vec2(.0,.5));
	vec3 drain=mix(vec3(.016,.036,.058),vec3(.133,.219,.244),edge(slots-.118));
	paving=mix(paving,drain,line(gutter,.124));
	paving=mix(paving,vec3(.142,.214,.271),line(gutter-.165,.027));
	rough=mix(.59,.241,wet);
	return paving*(1.-.301*wet);
}

vec3 auction(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	// Walnut and maple parquet set in alternating diagonal squares.
	vec2 u=mat2(vec2(.707107,.707107),vec2(-.707107,.707107))*p*.624;
	float flip=mod(floor(u.x)+floor(u.y),2.);
	vec2 plank=mix(u,u.yx,flip)*vec2(1.,4.);
	float h=hash(floor(plank));
	float grain=noise2(plank*vec2(2.,7.41)+h*vec2(.21,2.38));
	float groove=tile(plank);
	vec3 wood=mix(vec3(.143,.057,.041),vec3(.406,.191,.091),.18+.23*flip+.31*h+.24*cloud);
	wood*=.829+.184*grain+.117*fleck;
	wood*=.66+.34*smoothstep(.0,.041,groove);
	float frame=-rect(p-vec2(-.05,.345),vec2(12.3,7.475));
	vec3 gold=vec3(.719,.386,.083);
	wood=mix(wood,vec3(.046,.054,.068),edge(frame-.38));
	wood=mix(wood,gold,.72*max(line(frame-.446,.018),line(frame-.188,.033)));
	vec2 q=p-vec2(5.566,-4.232);
	float x=dot(q,vec2(-.815,.579));
	float z=dot(q,vec2(.579,.815));
	float width=1.641+clamp(x,0.,13.44)*.188;
	float dist=max(abs(z)-width,abs(x-6.36)-7.08);
	float along=(x<-.32||x>13.04)?z:x;
	float nap=.54+.36*smoothstep(-3.6,2.1,z)+.17*fleck+.071*cloud;
	vec3 rug=vec3(.261,.016,.041)*nap;
	vec2 repeat_uv=vec2(fract(along*1.36)-.5,(dist+.314)*1.78);
	float diam=abs(repeat_uv.x)+abs(repeat_uv.y);
	float border=max(line(dist+.123,.024),line(dist+.49,.029));
	rug=mix(rug,vec3(.059,.011,.024),line(dist+.309,.232));
	rug=mix(rug,gold*.75,max(border,.623*line(diam-.229,.031)));
	rug=mix(rug,vec3(.486,.115,.066),line(dist+.578,.009));
	float seam=tile(vec2(x*.924,z*.941));
	rug+=vec3(.026,.006,.004)*line(seam-.236,.014)*edge(dist+.643);
	float fringe=line(abs(x-6.36)-7.172,.087)*edge(abs(z)-width)*step(.37,fract(z*14.09));
	wood=mix(wood,gold*.77,fringe);
	rough=mix(.437,.88,edge(dist));
	lamp+=vec3(.116,.029,.01)*wash(p-vec2(-2.,-6.73),vec2(4.64,2.73));
	return mix(wood,rug,edge(dist));
}

vec3 rooftop(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	// Painted sectors bolt to the upper half of a copper observation deck.
	vec2 q=(p-vec2(-.17,.817))/vec2(1.0,.678);
	float radius=length(q);
	float arc=radius-10.593;
	float angle=atan(q.x,-q.y+.00001);
	vec2 panel=vec2(angle*5.72958,radius*.657);
	vec2 straight=(p+vec2(.17,.219))*vec2(.58,.673);
	float clear=1.-smoothstep(.02,.043,tile(straight));
	float h=hash(floor(straight));
	vec3 plate=mix(vec3(.126,.159,.229),vec3(.292,.352,.363),.36*cloud+.54*h);
	plate*=.721+.279*smoothstep(.0,.022,tile(straight));
	plate+=.021*clear;
	vec2 fix=abs(fract(straight)-.5)-.428;
	plate*=1.-.39*edge(length(fix)-.02);
	vec3 red=vec3(.653,.131,.048);
	vec3 lead=vec3(.041,.058,.084);
	vec3 buff=vec3(.812,.545,.261);
	float stain=.788+.184*fleck+.112*noise2(p*4.1);
	if(q.y<0.){
		float piece=hash(floor(panel));
		vec3 copper=mix(vec3(.262,.128,.093),vec3(.53,.304,.189),.443*piece+.457*cloud);
		copper*=.56+.44*smoothstep(.0,.035,tile(panel));
		copper+=.037*line(tile(panel)-.043,.012);
		plate=mix(plate,copper,edge(-arc-.308)*edge(arc-1.428));
		float rim=max(line(arc-.148,.052),line(arc+.373,.027));
		plate=mix(plate,buff,rim*.789);
		plate=mix(plate,red,line(arc-.927,.233)*.85);
		plate=mix(plate,lead,line(arc-.573,.032));
		float seams=abs(fract(panel.x)-.5);
		plate=mix(plate,lead,line(seams-.462,.039)*line(arc-.961,.173));
	}
	float sill=abs(p.x+.05)-11.619;
	plate=mix(plate,lead,line(sill,.37));
	plate=mix(plate,mix(buff,red,step(.442,fract((p.y+p.x)*1.259))),line(sill,.209));
	plate=mix(plate,lead,line(p.y-5.249,.094));
	plate=mix(plate,buff,line(p.y-5.078,.031)*.794);
	plate=mix(plate,vec3(.24,.325,.385),line(p.y-5.247,.076)*step(.648,fract(p.x*3.653)));
	vec2 shade_pos=vec2(mod(2.016*clock_time+18.93,39.1)-19.55,-7.842+.414*sin(clock_time*.72));
	plate*=1.-.221*wash(p-shade_pos,vec2(3.716,1.543));
	lamp+=vec3(.155,.057,.014)*wash(p-vec2(-12.38,-.984),vec2(3.12,9.62));
	rough=.561;
	return plate*stain;
}

vec3 factory(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	vec2 bricks=p*vec2(1.223,2.347);
	bricks.x+=.5*mod(floor(bricks.y),2.);
	vec3 blue=mix(vec3(.081,.161,.219),vec3(.264,.332,.389),hash(floor(bricks))*.334+.413*cloud);
	blue*=.69+.31*smoothstep(.0,.043,tile(bricks));
	blue+=.034*line(tile(bricks)-.054,.013);
	float rim=rect(p-vec2(-.05,.345),vec2(11.6,6.775));
	float left=length(p+vec2(3.,1.92))-1.02;
	float right=length(p-vec2(3.13,.71))-1.02;
	float base=min(left,right);
	blue*=.54+.46*smoothstep(.0,.527,base);
	float drift=.531*noise2(p*vec2(.359,.241))+.213*noise2(p*1.22)+.108*noise2(p*4.1)+.147*cloud;
	float bank=max(.789*smoothstep(-2.2,1.5,rim),.26*(1.-smoothstep(.0,.813,base)));
	float rut=abs(p.y-4.516-.791*sin(.316*p.x));
	float track=edge(rut-1.411);
	float tread=line(rut-.803,.157)*(.54+.4*step(.4,fract(5.4*p.x+abs(rut-.8)*3.13)));
	float snow=drift+bank-.121*track-.222*tread;
	vec3 ice=mix(vec3(.255,.403,.564),vec3(.734,.821,.932),smoothstep(.33,.802,snow)*.579+.336*cloud);
	ice*=.91+.152*fleck;
	float coverage=smoothstep(.494,.653,snow+fleck*.039);
	blue=mix(blue,ice,coverage);
	blue*=1.-.227*tread;
	float glint=step(.994,fleck)*smoothstep(.558,.803,snow)*(.32+.19*sin(clock_time*1.734+hash(floor(p*73.))*18.23));
	lamp+=vec3(.381,.561,.73)*glint;
	lamp+=vec3(.123,.046,.017)*wash(p-vec2(9.47,-5.476),vec2(3.12,3.62));
	rough=.771-.263*coverage;
	return blue;
}

vec3 garden(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	// Frosted panes soften the cast iron roof's shadow on octagonal tiles.
	vec2 uv=p*.987;
	vec2 u=fract(uv)-.5;
	float octagon=max(max(abs(u.x),abs(u.y))-.486,abs(u.x)+abs(u.y)-.782);
	float clay=hash(floor(uv));
	vec3 terra=mix(vec3(.391,.134,.073),vec3(.758,.378,.17),.37*clay+.441*cloud+.136*fleck);
	vec3 grout=vec3(.508,.392,.224);
	vec3 path=mix(grout,terra,edge(octagon));
	float gap=abs(u.x)+abs(u.y);
	path=mix(path,vec3(.043,.213,.159),edge(.826-gap));
	path=mix(path,vec3(.589,.293,.075),line(gap-.896,.013));
	path+=.041*line(octagon+.044,.014);
	float a=rect(p-vec2(.195,5.685),vec2(2.335,2.715));
	float b=rect(p+vec2(4.895,.98),vec2(1.205,1.41));
	float c=rect(p+vec2(.175,2.61),vec2(3.515,1.79));
	float d=rect(p-vec2(4.76,-1.03),vec2(1.42,1.5));
	float e=rect(p+vec2(10.77,2.46),vec2(2.2,.94));
	float f=rect(p-vec2(10.75,1.215),vec2(2.26,1.295));
	float beds=min(min(min(a,b),min(c,d)),min(e,f));
	float rim=-rect(p-vec2(-.05,.345),vec2(12.6,7.775));
	float fillet=min(rim,beds);
	path=mix(path,vec3(.041,.183,.141),line(fillet-.164,.163));
	path=mix(path,vec3(.653,.351,.094),line(fillet-.218,.024));
	float moss=1.-smoothstep(.073,.439,fillet*(.53+.5*cloud)+.196*fleck);
	path=mix(path,vec3(.068,.123,.052),moss*.66);
	float beam=abs(fract((p.x-.243*p.y+.024*p.x*p.y)*.241)-.5);
	float rafters=1.-smoothstep(.001,.069,beam);
	float shade=1.-smoothstep(0.,3.972,rim);
	path*=1.-.16*rafters-.239*shade;
	lamp+=vec3(.127,.059,.011)*wash(p-vec2(8.861,-4.448),vec2(4.614,3.083));
	rough=.623;
	return path;
}

vec3 terminal(vec2 p,float fleck,float cloud,inout vec3 lamp,inout float rough){
	vec2 q=p-vec2(-.05,.345);
	vec2 cell=(q+vec2(.0,.119))*vec2(.728,.79);
	float seam=tile(cell);
	float mix0=hash(floor(cell));
	vec3 terrazzo=mix(vec3(.174,.249,.306),vec3(.351,.452,.515),.351*cloud+.295*mix0);
	terrazzo*=.962+.067*fleck;
	terrazzo+=.073*step(.964,fleck);
	terrazzo*=.758+.242*smoothstep(.0,.017,seam);
	float distance=-rect(q,vec2(10.986,6.004));
	vec3 slate=vec3(.04,.112,.173);
	vec3 teal=vec3(.038,.268,.316);
	vec3 tangerine=vec3(.974,.279,.056);
	float doors=abs(q.x)-10.689;
	float boundary=abs(q.y)-5.425;
	float arch=rect(q,vec2(9.879,4.896))-.881;
	terrazzo=mix(terrazzo,slate*(.84+.21*cloud),edge(.04-distance)*.632);
	terrazzo=mix(terrazzo,teal,line(arch,.427)*.68);
	terrazzo=mix(terrazzo,vec3(.653,.774,.754),line(arch+.47,.036));
	terrazzo=mix(terrazzo,tangerine,line(arch-.477,.033));
	float passage=line(boundary-.968,.231)*step(.496,fract(q.x*.961));
	float ramp=line(doors-.767,.235)*step(.489,fract(q.y*.959));
	terrazzo=mix(terrazzo,vec3(.369,.505,.584),max(ramp,passage)*.389);
	float reflectors=line(tile(p*vec2(.259,.543)+vec2(.087,.221))-.193,.023);
	lamp+=vec3(.022,.043,.058)*reflectors*(.36+.584*cloud);
	lamp+=vec3(.08,.14,.194)*wash(p-vec2(-3.48,-7.17),vec2(8.06,2.24));
	rough=.414;
	return terrazzo;
}

void fragment(){
	vec2 p=street;
	float fleck=hash(floor(p*119.));
	float cloud=noise2(p*.58);
	float rough=.62;
	vec3 lamp=vec3(0.);
	vec3 ground=vec3(.22,.25,.29);
	if(chapter==35)ground=alley(p,fleck,cloud,lamp,rough);
	if(chapter==36)ground=auction(p,fleck,cloud,lamp,rough);
	if(chapter==37)ground=rooftop(p,fleck,cloud,lamp,rough);
	if(chapter==38)ground=factory(p,fleck,cloud,lamp,rough);
	if(chapter==39)ground=garden(p,fleck,cloud,lamp,rough);
	if(chapter==40)ground=terminal(p,fleck,cloud,lamp,rough);
	float rim=-rect(p-vec2(-.05,.345),vec2(12.6,7.775));
	ground*=.62+.38*smoothstep(.0,.652,rim);
	lamp+=vec3(.003,.073,.055)*wash(p-vec2(-8.25,6.22),vec2(1.9,1.14));
	if(warning>.1){
		vec3 siren=mix(vec3(.082,.002,.013),vec3(.002,.025,.089),smoothstep(-.66,.66,-sin(clock_time*12.)));
		lamp+=siren*wash(p-vec2(-8.93,3.45),vec2(3.46,4.41));
	}
	if(OUTPUT_IS_SRGB){
		ground=pow(max(vec3(0.),ground),vec3(.686));
		lamp=pow(max(vec3(0.),lamp),vec3(.75))*.84;
	}
	ALBEDO=ground;
	EMISSION=lamp;
	ROUGHNESS=rough;
	SPECULAR=.237;
}
