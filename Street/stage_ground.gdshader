shader_type spatial;
render_mode diffuse_burley;

uniform int chapter = 2;
uniform float clock_time;
uniform float warning;
uniform float backup;
uniform float split;
uniform vec3 primary : source_color;
uniform vec3 secondary : source_color;
uniform vec3 trim : source_color;
uniform vec3 ticker : source_color;
uniform vec2 centre;
uniform bool outside = false;
uniform bool inserted = false;
varying vec2 p;

void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

float hash(vec2 a){
	vec3 u=fract(a.xyx*vec3(.1195,.1815,.1321));
	u+=dot(u,u.zxy+19.19);
	return fract((u.x+u.y)*u.z);
}
float wash(vec2 a){
	vec2 b=floor(a);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(a));
	return mix(mix(hash(b),hash(b+vec2(1,0)),f.x),mix(hash(b+vec2(0,1)),hash(b+1.),f.x),f.y);
}
float sheen(vec2 a,vec2 r){
	vec2 d=a/r;
	return 1./(1.+dot(d,d)*1.6);
}
float edge(vec2 a){
	vec2 d=.5-abs(fract(a)-.5);
	return min(d.x,d.y);
}
float band(float f,float w){
	return 1.-smoothstep(w*.57,w,abs(f));
}
vec3 hull(vec2 a,float t){
	float wave = wash(a*vec2(1.,3.)+vec2(.19*t,.22*t));
	float swell = wash(a*vec2(.7,6.)-vec2(.34*t,.2*t));
	float lace = wash(a*vec2(.94,14.)+wave+swell+vec2(0.,t*.46));
	float rim = min(abs(12.65-abs(a.x+.05)),abs(7.81-abs(a.y-.345)));
	float foam = smoothstep(.53,.8,(lace+.21*wave-.41*rim));
	vec3 c = mix(vec3(.007,.022,.071),vec3(.015,.215,.265),wave*swell);
	c += vec3(.16,.44,.58)*foam + vec3(.028,.10,.186)*pow(lace,4.)*1.72;
	c += vec3(.39,.075,.018)*sheen(a-vec2(-13.6,-5.),vec2(1.4,7.))*lace;
	return c;
}
vec3 furnace(vec2 a,float t){
	float flow=wash(a*vec2(.38,.94)+vec2(-t*.34,t*.14));
	float m=wash(a*2.8+vec2(t*.28,0.)+flow*3.);
	float sparks=wash(a*3.5+vec2(-t*.12,0.)+m*.9);
	float flame=clamp(.62*flow+.27*m+.27*sparks,0.,1.);
	vec3 hot=mix(vec3(.14,.009,.001),vec3(1.45,.22,.008),smoothstep(.28,.59,flame));
	return mix(hot,vec3(2.52,.72,.035),smoothstep(.66,.73,flame));
}
vec3 stars(vec2 a,float t){
	vec2 s=a*2.8;
	float seed=hash(floor(s));
	float twinkle=.68+.32*sin(t*1.36+seed*33.);
	float sparkle=step(.81,seed)*band(length(fract(s)-.5),.068)*twinkle;
	float cloud=wash(a*.19+vec2(t*.04,0.))*wash(a*.37);
	return vec3(.037,.012,.135)*cloud+vec3(.19,.37,.75)*sparkle;
}
void fragment(){
	vec2 q=p-vec2(-.05,.345);
	vec2 rim=vec2(12.60,7.775)-abs(q);
	float border = min(rim.x,rim.y);
	float t=clock_time;
	vec3 base=primary;
	vec3 light=vec3(0.);
	float grain=hash(floor(p*61.));
	float smoothness=.7;
	float fog=wash(p*.38);
	vec2 g=p;
	if(outside){
		base=vec3(.012,.020,.045)*(.62+fog);
		if(chapter==2){
			light=hull(p,t)*.75;
			smoothness=.33;
		}else if(chapter==9){
			light=furnace(p,t)*(inserted ? .52 : .23);
		}else if(chapter==12 || chapter==11){
			light=stars(p,t);
		}else if(chapter==4 || chapter==8){
			base=secondary*.4*(.54+fog);
		}else{
			light=ticker*.14*exp(-abs(border)*2.4);
		}
	}else{
		if(chapter==2){
			g=(p+vec2(.8,.3))*vec2(.38,1.94);
			g.x+=floor(g.y)*.5;
			base=mix(primary,secondary,.34+.3*hash(floor(g)));
			base*=.78+.42*wash(p*vec2(.78,25.1)+fog*1.22);
			base*=.47+.53*smoothstep(.003,.023,edge(g));
			base*=.91+.16*hash(floor(g));
			vec2 s=abs(fract(g)-.5);
			base*=1.-.54*band(length(vec2((s.x-.442)*4.7,s.y-.252)),.062);
			smoothness=.49;
			float water=wash(p*vec2(.99,2.86))*.72+.28*wash(p*vec2(2.11,9.78));
			light+=vec3(.017,.082,.13)*smoothstep(.63,.65,water);
		}
		if(chapter==3){
			vec2 d=abs(fract((p+vec2(.133,.604))*.94)-.5);
			float filigree=band(d.x+d.y-.44,.033)+band(d.x+d.y-.51,.02)*.74;
			base = p.y<split ? primary : secondary;
			base*=.86+filigree*.19;
			base+=trim*.13*band(length(d),.057);
			base=mix(base,trim,.54*max(band(border-.31,.049),band(border-.44,.024)));
			smoothness=.94;
		}
		if(chapter==4 || chapter==8){
			g=(p+.8)/vec2(3.2,2.53);
			base=mix(primary,secondary,.31*step(.47,hash(floor(g))));
			base*=.83+.29*fog;
			base*=.52+.48*smoothstep(.001,.009,edge(g));
			base*=.94+.073*wash(p*2.);
			float damp=wash(p*vec2(.67,1.95))*.68+.32*wash(p*vec2(1.97,6.23));
			float streak=wash(p*vec2(.52,11.78)+vec2(t*.12,0.));
			light+=vec3(.011,.027,.039)*smoothstep(.54,.67,damp)*(.51+streak);
			smoothness=mix(.79,.44,damp);
			if(chapter==4){
				base=mix(base,secondary,.74*step(split,p.x));
			}
		}
		if(chapter==5 || chapter==10){
			g=mat2(vec2(.54,.54),vec2(-.54,.54))*(p-centre);
			if(chapter==10)g=p/1.25;
			float n=mod(floor(g.x)+floor(g.y),2.);
			base=mix(primary,secondary,n);
			float marble=wash(p*1.13+wash(p*.69)*3.);
			base*=.9+marble*.16+band(marble-.574,.035)*.084;
			base*=.67+.33*smoothstep(.003,.017,edge(g));
			smoothness=.5;
			if(chapter==5){
				base=mix(base,trim,.69*band(border-.52,.065));
				base+=trim*.28*band(edge(g),.016);
			}else{
				base=mix(base,trim,.45*band(border-.36,.077));
				vec2 h=abs(fract(g)-.5);
				base=mix(base,vec3(.035,.056,.082),smoothstep(.86,.889,h.x+h.y));
			}
		}
		if(chapter==6 || chapter==11){
			g=(p+vec2(.8,.3))*vec2(.46,2.41);
			if(chapter==6)g=mat2(vec2(.39,1.25),vec2(.39,-1.25))*p;
			g.x+=floor(g.y)*.24;
			base=mix(primary,secondary,hash(floor(g)));
			base*=.76+.38*wash(g*vec2(1.14,8.91)+fog*1.36);
			base*=.66+.34*smoothstep(.0,.018,edge(g));
			smoothness=.59;
			if(chapter==11){
				vec2 sc=p-centre;
				float r=length(sc);
				float a=atan(sc.y,sc.x);
				base*=.9+.17*smoothstep(.16,.21,fract(a*9.549));
				base=mix(base,trim,.44*max(band(r-6.1,.045),band(r-6.26,.056)));
			}
		}
		if(chapter==7){
			float r=length((p-centre)*vec2(.71,1.));
			g=p*vec2(.54,2.58);
			g.x+=floor(g.y)*.5;
			base=primary*(.79+.25*hash(floor(g)));
			base*=.61+.39*smoothstep(.001,.02,edge(g));
			if(p.y>split){
				vec2 f=abs(fract(p)-.5);
				base=secondary*(.91+.17*band(f.x+f.y-.34,.044));
			}
			base=mix(base,trim,.46*max(band(r-3.33,.06),band(r-3.21,.026)));
			base*=.75+.31*smoothstep(-.3,.78,cos(p.x*1.45+p.y*.4));
			smoothness=.73;
		}
		if(chapter==9 || chapter==12){
			g=(p+vec2(0.,.15))/vec2(1.42,1.21);
			vec2 a=abs(fract(g)-.5);
			base=mix(primary,secondary,.84*hash(floor(g)));
			base*=.57+.43*smoothstep(.005,.027,edge(g));
			base*=1.-.41*band(length(a-vec2(.442,.435)),.029);
			float vent=step(.36,a.y)*step(a.x,.27)*step(.41,fract(g.x*19.));
			base*=1.-.57*vent;
			if(chapter==9){
				light+=ticker*vent*.105;
				light+=vec3(.43,.022,.002)*exp(-border*1.84);
			}else{
				vec3 lamp=mix(ticker,vec3(1.,.026,.085),backup);
				light+=lamp*band(a.x-.475,.019)*step(a.y,.22)*.23;
				light+=lamp*exp(-border*1.97)*.07;
				smoothness=.48;
			}
		}
		base*=.95+.092*grain;
		base*=.54+.46*smoothstep(.0,.93,border);
		light+=vec3(.005,.13,.086)*sheen(p-vec2(-8.25,6.22),vec2(2.,1.26));
		if(warning>.1){
			vec3 siren=mix(vec3(.07,.002,.013),vec3(.002,.025,.084),smoothstep(-.66,.66,-sin(t*12.)));
			light+=siren*sheen(p-vec2(-8.93,3.45),vec2(3.46,4.41));
		}
	}
	ALBEDO=base;
	EMISSION=light;
	ROUGHNESS=smoothness;
	SPECULAR=.21;
}
