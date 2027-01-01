shader_type spatial;
render_mode diffuse_burley;

// Simulated studio cards give glazed porcelain and chrome a readable
// reflection even on a stage with only a flat environment colour.
uniform int finish;
uniform float clock_time;
varying vec3 origin;
varying vec3 paint;
uniform ivec4 digits = ivec4(63,63,63,63);
uniform bool victory;
varying float segment;

void vertex(){
	origin = MODEL_MATRIX[3].xyz;
	paint = INSTANCE_CUSTOM.rgb;
	segment = INSTANCE_CUSTOM.a * 255.;
}
float line(float a,float w) { return 1.-smoothstep(w*.54,w,abs(a)); }

void fragment(){
	vec3 c = paint;
	vec3 r = reflect(-VIEW,NORMAL);
	float edge = pow(1.0-clamp(dot(VIEW,NORMAL),0.,1.),2.4);
	float window = line(r.x+r.z*.5-.04,.18)*smoothstep(-.05,.42,r.y);
	float side = line(r.x+.76,.065)*smoothstep(-.7,.3,r.y);
	vec3 light = vec3(0.);
	float rough = .27;
	float metal = .12;
	if(finish==12){
		// Blue-black floor, bright strip lights, lavender horizon and warm sign.
		vec3 room = mix(vec3(.045,.02,.09),vec3(.25,.45,.72),smoothstep(-.08,.11,r.y));
		room += vec3(.72,.80,.95)*line(r.y-.36,.125);
		room += vec3(.54,.14,.12)*line(r.y+.48,.13);
		room += vec3(.12,.37,.63)*line(r.y+.19,.08);
		c = paint*.52;
		light = paint*(room+.85*(window+side)+edge*vec3(.32,.43,.52));
		metal=.78;
		rough=.18;
	}else if(finish==13){
		float phase = dot(origin,vec3(.48,-.28,.39)) - clock_time*2.55;
		float pulse = smoothstep(.1,1.,cos(phase));
		light = paint*(.78 + 2.7*pulse);
		c *= .1;
	}else if(finish==17){
		int index=int(round(segment));
		bool lit=index>=28 || (digits[min(3,index/7)]&(1<<(index%7)))!=0;
		float power=victory ? 2.08+1.72*sin(clock_time*9.5) : 1.48;
		light = lit ? paint*power : vec3(.041,.006,.018);
		c *= .021;
	}else if(finish==19){
		float panel=floor(UV.x*8.);
		vec3 blue=vec3(.037,.274,.68);
		vec3 cream=vec3(1.,.72,.281);
		vec3 red=vec3(.75,.041,.06);
		c=mix(blue,paint,step(3.9,panel));
		c=mix(c,cream,mod(panel,2.));
		c=mix(c,red,step(.412,abs(UV.y-.5)));
		light=vec3(.68,.72,.81)*(window*.47+side*.2+edge*.066);
		rough=.27;
	}else if(finish==18){
		vec3 gold=vec3(.89,.43,.087);
		float trim=max(line(UV.y-.932,.035),line(UV.y-.103,.014));
		c=mix(c,gold,trim);
		c*=.825+.139*cos(UV.x*6.28318-3.1)+.027*cos(UV.x*43.);
		light=c*(.073+.13*edge+.24*trim);
		rough=.85;
		metal=0.;
	}else if(finish==15){
		float fibres = cos(UV.x*53.)*sin(UV.y*32.);
		c *= .95+.055*fibres;
		rough=.88;
		metal=0.;
		light = paint*(.023+.14*edge);
	}else{
		if(finish==14){
			float angle = UV.x*37.69911;
			float y = UV.y;
			float rim = max(max(line(y-.845,.026),line(y-.106,.024)),line(y-.751,.011));
			float leaf = line(y-.47-.125*sin(angle),.011);
			vec2 petals = vec2(sin(angle), (y-.46)*4.6);
			float a = atan(petals.y,petals.x+.00001);
			float flower = 1.0-smoothstep(.48,.56,length(petals)+.13*cos(a*5.));
			flower *= smoothstep(.08,.16,length(petals));
			c = mix(c,vec3(.012,.085,.26),max(rim,max(leaf,flower))*.92);
		}
		rough = finish==16 ? .33 : .19;
		metal = finish==16 ? .16 : .055;
		light = vec3(.61,.78,.94)*(window*.61+side*.34+edge*.15);
		light += c*.061;
	}
	ALBEDO=c;
	EMISSION=light;
	ROUGHNESS=rough;
	METALLIC=metal;
	SPECULAR=.35;
}

