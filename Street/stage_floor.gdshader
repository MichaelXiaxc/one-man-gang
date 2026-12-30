shader_type spatial;

uniform int site;
uniform float clock_time;
uniform float canopy;
uniform float warning;
uniform float backup;
uniform vec3 neon : source_color;
uniform vec3 accent : source_color;
uniform vec3 tiles : source_color;
uniform vec3 vault : source_color;

varying vec2 p;
void vertex() {
	p = VERTEX.xz;
}

float hash(vec2 p0) {
	vec3 p3 = fract(p0.xyx * vec3(.11369, .13787, .11987));
	p3 += dot(p3, p3.yzx + 19.19);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),
				mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),u.x),u.y);
}
float edge(vec2 grid) {
	vec2 h = .5-abs(fract(grid)-.5);
	return min(h.x,h.y);
}
float pool(vec2 d,vec2 scale) {
	vec2 r = d / scale;
	return 1./(1.+dot(r,r)*2.7);
}
float strip(float d,float width) {
	return 1.0 - smoothstep(width*.75,width,abs(d));
}
void fragment() {
	vec2 q = p - vec2(1.5,-2.2);
	float t = clock_time;
	float grain = hash(floor(p * 65.0));
	vec3 light = vec3(0.);
	vec3 base = vec3(0.);
	SPECULAR = 0.26;
	ROUGHNESS = .76;
	if(abs(q.x) < 9.52 && abs(q.y) < 5.32) {
		// Each location uses a different finish and bond pattern.
		vec2 grid = (p+vec2(8.0,7.5)) / vec2(1.0,.965);
		float seam = 0.012;
		bool stock = p.y < -2.60;
		base = stock ? vault : tiles;
		if(site == 1) {
			float check = mod(floor(grid.x)+floor(grid.y),2.);
			base *= mix(.95,1.03,check);
			if(!stock){
				if(abs(p.y-2.72) < .07) base *= vec3(.41,.61,.67);
				vec2 g = abs(fract(grid)-.5);
				base *= 1.-.32*smoothstep(.91,.94,g.x+g.y);
			}
		}
		if(site == 2 || site == 5) {
			grid = mat2(vec2(.80,.80),vec2(-.80,.80))*(p+vec2(4.5,2.6));
			float diamond = mod(floor(grid.x)+floor(grid.y),2.);
			base *= mix(.78,1.04,diamond);
			float m = noise(grid*3.4+noise(grid*4.2)*.4);
			base *= 1.+smoothstep(.78,.79,m)*.13;
			if(abs(abs(q.x)-8.94)<.06 || abs(abs(q.y)-4.75)<.06) base = mix(base,accent,.40);
			seam = .008;
		}
		if(site == 3) {
			grid = p.yx * vec2(.54,2.5);
			grid.x += floor(grid.y)*.25;
			base *= .86+.22*noise(p*vec2(40.,2.5));
			seam = .009;
		}
		if(site == 4) {
			grid *= 1.2;
			vec2 a = abs(fract(grid)-.5);
			base *= .98 + .19*strip(a.x+a.y-.42,.048);
			float u = abs(p.x+4.5);
			if(u>1.65 && u<1.9) base = mix(base,accent,.59);
			if(u<1.6) base *= 1.35;
			seam = .001;
		}
		if(site == 6) {
			grid *= vec2(.66,1.0);
			vec2 d = abs(fract(grid)-.5);
			if(d.x>.34 && d.y>.435 && fract(grid.x*18.)<.48) base *= .52;
			if(d.x>.48 && d.y<.28) light += mix(accent*.28,vec3(.47,.03,.11),backup);
			seam = .013;
		}
		base *= .925+.14*hash(floor(grid));
		base *= .74+.26*smoothstep(seam*.4,seam*1.9,edge(grid));
		base *= .91+.14*grain;
		float ao = min(9.52-abs(q.x),5.32+q.y);
		float sill = abs(p.y+2.6);
		ao = min(ao,max(1.75-abs(p.x+4.5),sill));
		base *= .38+.62*smoothstep(.0,1.21,ao);
		light += neon*(.022*strip(p.y-3.,.45)+.06*pool(p-vec2(-4.5,-5.3),vec2(1.5)));
		ROUGHNESS = .68;
	} else {
		// Wet asphalt. Correlated ripples break shop signs into strips of reflected light.
		float field = .57*noise(p*.59)+.24*noise(p*vec2(2.,4.))+ .19*noise(p*vec2(4.,13.));
		float wet = smoothstep(.43,.461,field);
		float ripple = noise(p*vec2(.72,15.)+vec2(0.,t*.36))-.5;
		float flicker = noise(p*vec2(3.2,34.)+vec2(0.,t));
		float jitter = ripple+.26*(flicker-.5);
		vec2 uv = p+vec2(jitter*1.6,.16*ripple);
		base = vec3(.014,.032,.076) * (.72+.37*grain+.30*noise(p*.6));
		bool sidewalk = p.y<4.45&&abs(q.x)<10.82;
		if(sidewalk){
			vec2 slab = p*vec2(.85,1.18)+.78;
			base = vec3(.047,.083,.141)*(.83+.27*hash(floor(slab)));
			base *= .42+.58*smoothstep(.005,.032,edge(slab));
			base *= .88+.18*grain;
		}
		base *= (1.-.25*wet);
		float streak = max(.19,.31+flicker*.33+wet*.53+1.09*ripple);
		float fade = 1.-smoothstep(5.,16.,uv.y);
		vec3 shop = neon*(pool(uv-vec2(3.5,4.2),vec2(6.,8.))*.37 + pool(uv-vec2(-7.9,4.),vec2(1.,7.))*.22);
		shop += accent*(pool(uv-vec2(-3.7,4.),vec2(2.5,9.))*.35 + pool(uv-vec2(9.8,4.),vec2(2.7,9.))*.55);
		shop += vec3(1.,.43,.18)*pool(uv-vec2(.7,4.),vec2(2.,5.))*.22;
		shop *= (.45+canopy*.7)*smoothstep(2.9,4.1,p.y)*fade;
		vec3 street = vec3(.06,.31,.62)*pool(uv-vec2(-11.,.5),vec2(3.,8.));
		street += vec3(.04,.31,.65)*pool(uv-vec2(12.,-5.),vec2(4.,11.));
		street += vec3(.53,.032,.22)*pool(uv-vec2(-13.,-2.),vec2(2.,8.));
		street += vec3(.22,.06,.5)*pool(uv-vec2(12.88,4.),vec2(1.8,8.));
		street += vec3(.0,.48,.33)*pool(uv-vec2(-8.5,6.35),vec2(2.,1.2));
		street += vec3(.47,.14,.052)*pool(uv-vec2(3.8,10.),vec2(4.,1.8));
		vec3 siren = mix(vec3(.64,.02,.09),vec3(.03,.15,.75),smoothstep(-.5,.5,-sin(t*14.)));
		street += warning*siren*pool(uv-vec2(-9.65,2.93),vec2(2.31,4.5));
		street += warning*siren*.19*pool(uv-vec2(-5.8,6.45),vec2(5.51,2.8));
		light += (shop+street)*streak*.46;
		ROUGHNESS = mix(.69,.34,wet);
		// Individual raindrops leave short, expanding circles on the wet streets.
		vec2 rr = p*vec2(1.24,1.61);
		float tick = hash(floor(rr));
		float age = fract(tick*30.+t*1.5);
		vec2 dr = fract(rr)-.5+vec2(tick-.5,fract(tick*11.)-.5)*.57;
		float wave = 1.-smoothstep(.008,.041,abs(length(dr)-age*.24));
		if(tick < .39) light += vec3(.16,.27,.38)*wave*age*(1.-age)*2.;
	}
	ALBEDO = base;
	EMISSION = light;
}



