shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform float clock_time;
uniform float looseness=1.;
uniform float delay;
uniform int design;

void vertex(){
	// Each sheet is pegged along its top edge. A gust first lifts the
	// bottom from the wall, then travels across the width of the sheet.
	float f=UV.y*UV.y*looseness;
	float wave=clock_time*2.36+delay+4.17*UV.x-UV.y*3.213;
	VERTEX.z+=f*(.112+.067*sin(wave)+.074*sin(clock_time*3.614+delay));
	VERTEX.x+=f*.047*cos(clock_time*2.297+delay);
	VERTEX.y+=f*.032*(1.+sin(wave));
	NORMAL=normalize(NORMAL+f*vec3(-.19*cos(wave),.13*sin(wave),.0));
}

const vec3 BLACK=vec3(.011,.025,.027);
const vec3 RED=vec3(.729,.041,.018);
const vec3 JADE=vec3(.006,.253,.201);
const vec3 YELLOW=vec3(.976,.469,.052);
const vec3 PULP=vec3(.968,.741,.452);
const vec3 CREAM=vec3(1.,.907,.656);

float hash(vec2 uv){
	vec3 h=fract(uv.xyx*vec3(.1142,.1023,.0973));
	h+=dot(h,h.zxy+54.076);
	return fract((h.x+h.y)*h.z);
}
float fill(float f){
	float aa=max(.005,fwidth(f)*.549);
	return 1.-smoothstep(-aa,aa,f);
}
float band(float d,float w){return fill(abs(d)-w);}
float disk(vec2 q,vec2 c,float r){return length(q-c)-r;}
float oval(vec2 q,vec2 c,vec2 r,float a){
	vec2 v=q-c;
	vec2 u=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*v;
	return (length(u/r)-1.)*min(r.x,r.y);
}
float bloom(vec2 q,vec2 c,float r){
	vec2 t=(q-c)/r;
	return (length(t)-.832-.161*cos(5.*atan(t.y,t.x)+.266))*r;
}
float stem(vec2 q,vec2 a,vec2 b,float d){
	vec2 ab=b-a;
	return length(q-a-ab*clamp(dot(q-a,ab)/dot(ab,ab),.0,1.))-d;
}
vec3 stamp(vec3 base,float f,vec3 ink){
	return mix(mix(base,BLACK,fill(f-.029)),ink,fill(f));
}

vec3 hare(vec2 q){
	vec3 print_color=PULP;
	print_color=stamp(print_color,disk(q,vec2(.111,.146),.686),RED);
	print_color=stamp(print_color,oval(q,vec2(-.167,-.759),vec2(.607,.212),-.196),JADE);
	print_color=stamp(print_color,disk(q,vec2(.553,-.143),.194),CREAM);
	float back=oval(q,vec2(.131,-.296),vec2(.433,.411),-.643);
	float head=oval(q,vec2(-.321,.137),vec2(.367,.301),.43);
	float ear=oval(q,vec2(-.421,.668),vec2(.131,.487),.193);
	ear=min(ear,oval(q,vec2(-.084,.664),vec2(.136,.511),-.553));
	float legs=oval(q,vec2(.127,-.625),vec2(.376,.092),-.094);
	legs=min(legs,oval(q,vec2(-.403,-.298),vec2(.137,.279),-.613));
	print_color=stamp(print_color,min(min(back,head),min(ear,legs)),CREAM);
	float inner=oval(q,vec2(-.421,.714),vec2(.052,.316),.193);
	inner=min(inner,oval(q,vec2(-.052,.715),vec2(.057,.362),-.553));
	print_color=mix(print_color,RED,fill(inner));
	print_color=mix(print_color,BLACK,fill(disk(q,vec2(-.447,.205),.069)));
	print_color=mix(print_color,RED,fill(disk(q,vec2(-.662,.045),.051)));
	print_color=mix(print_color,RED,fill(stem(q,vec2(-.462,-.167),vec2(-.043,.016),.062)));
	print_color=stamp(print_color,bloom(q,vec2(.523,.794),.25),YELLOW);
	print_color=mix(print_color,RED,fill(disk(q,vec2(.523,.794),.081)));
	float blossom=bloom(q,vec2(.433,-.671),.312);
	print_color=stamp(print_color,blossom,RED);
	print_color=mix(print_color,YELLOW,fill(disk(q,vec2(.433,-.671),.104)));
	return print_color;
}

vec3 carp(vec2 p){
	vec3 dye=PULP;
	float sun=disk(p,vec2(-.119,.164),.659);
	dye=stamp(dye,sun,YELLOW);
	float pool=disk(p,vec2(.437,-1.327),.66);
	pool=min(pool,disk(p,vec2(-.389,-1.194),.599));
	dye=stamp(dye,pool,JADE);
	dye=mix(dye,CREAM,band(pool+.094,.024));
	float fins=oval(p,vec2(.49,-.459),vec2(.171,.498),-.433);
	fins=min(fins,oval(p,vec2(.197,-.664),vec2(.163,.472),.159));
	fins=min(fins,oval(p,vec2(.374,.329),vec2(.125,.456),.819));
	dye=stamp(dye,fins,CREAM);
	float fish=oval(p,vec2(-.101,.147),vec2(.411,.765),.659);
	dye=stamp(dye,fish,RED);
	float cheek=disk(p,vec2(-.563,.695),.596);
	dye=mix(dye,BLACK,band(cheek,.028)*fill(fish));
	dye=stamp(dye,disk(p,vec2(-.331,.521),.124),CREAM);
	dye=mix(dye,BLACK,fill(disk(p,vec2(-.37,.563),.062)));
	vec2 uv=mat2(vec2(.771,-.635),vec2(.635,.771))*p*3.862;
	uv.x+=mod(floor(uv.y),2.)*.5;
	float scale=length((fract(uv)-vec2(.5,.566))*vec2(.94,1.31))-.466;
	dye=mix(dye,YELLOW,band(scale,.073)*fill(fish+.055)*fill(-cheek+.133));
	dye=stamp(dye,oval(p,vec2(-.324,-.23),vec2(.36,.118),.56),CREAM);
	dye=stamp(dye,bloom(p,vec2(.374,.841),.281),RED);
	return mix(dye,YELLOW,fill(disk(p,vec2(.377,.844),.092)));
}

vec3 flowers(vec2 p){
	vec3 paint=PULP;
	paint=stamp(paint,disk(p,vec2(.039,.176),.677),JADE);
	paint=stamp(paint,oval(p,vec2(-.224,-.339),vec2(.154,.706),.82),YELLOW);
	paint=stamp(paint,oval(p,vec2(.268,-.171),vec2(.186,.726),-.634),YELLOW);
	paint=stamp(paint,bloom(p,vec2(-.217,.35),.601),RED);
	paint=mix(paint,CREAM,band(bloom(p,vec2(-.212,.36),.432),.026));
	paint=stamp(paint,disk(p,vec2(-.217,.35),.174),YELLOW);
	paint=stamp(paint,bloom(p,vec2(.426,.713),.303),RED);
	paint=stamp(paint,disk(p,vec2(.426,.713),.115),YELLOW);
	float vase=oval(p,vec2(.0,-.7),vec2(.376,.43),.0);
	vase=min(vase,oval(p,vec2(.0,-.347),vec2(.312,.067),.0));
	paint=stamp(paint,vase,RED);
	return mix(paint,CREAM,band(vase+.104,.024));
}

void fragment(){
	vec2 p=(UV-.5)*vec2(2.,-2.66);
	float fiber=hash(floor(p*vec2(147.,174.)));
	vec3 dye;
	if(design==0)dye=hare(p);
	else if(design==1)dye=carp(p);
	else dye=flowers(p);
	float outer=max(abs(p.x)-.88,abs(p.y)-1.213);
	dye=mix(dye,RED,band(outer,.034));
	dye=mix(dye,BLACK,band(outer+.062,.018));
	dye*=.891+.14*fiber+.025*cos(91.*p.y);
	if(OUTPUT_IS_SRGB)dye=pow(dye,vec3(.67));
	ALBEDO=dye;
	EMISSION=dye*.137;
	ROUGHNESS=.942;
}
