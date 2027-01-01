shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float clock_time;
uniform float ovation = -1.;
varying vec3 center;
varying vec3 p;
varying float gold;
void vertex(){
	center=MODEL_MATRIX[3].xyz;
	p=VERTEX;
	gold=step(.391,INSTANCE_CUSTOM.g);
}
void fragment(){
	// A single match passes from the eastern eave to the western eave.
	// Light lingers after it has passed and drops out on a rewind.
	float age=ovation-(12.71-center.x)*.032;
	float strike=smoothstep(0.,.093,age);
	float flare=strike*(1.-smoothstep(.109,.314,age));
	float pulse=.5+.5*sin(4.783*center.x+clock_time*1.721);
	vec3 cold=mix(vec3(.562,.021,.012),vec3(.826,.223,.047),gold)*(.942+.127*pulse);
	vec3 hot=mix(vec3(2.071,.414,.051),vec3(2.083,1.012,.311),gold);
	float shade=smoothstep(.0,.51,abs(p.y));
	vec3 c=mix(cold,hot,strike)+vec3(1.226,.981,.541)*flare;
	c*=1.-.291*shade;
	ALBEDO=OUTPUT_IS_SRGB?pow(c,vec3(.72)):c;
}

