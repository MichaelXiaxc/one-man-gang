shader_type spatial;
render_mode unshaded;
uniform int chapter;
uniform float clock_time;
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
void fragment(){
	vec2 p=street;
	vec3 tint=vec3(.013,.016,.032);
	if(chapter==35){
		float wave=noise2(p*vec2(.58,5.38)+vec2(clock_time*.49,0.));
		tint=vec3(.012,.046,.081)*(.77+.83*wave);
		tint+=vec3(.087,.166,.192)*pow(wave,8.);
	}
	if(chapter==37){
		// Looking down across the cloud bank and the distant street grid.
		vec2 q=p+vec2(.0,11.481);
		float sunrise=.67*smoothstep(-15.,7.,-q.x)+.33*smoothstep(-10.,9.,-q.y);
		tint=mix(vec3(.195,.318,.612),vec3(1.093,.514,.184),sunrise);
		vec2 z=(q+vec2(.482*clock_time,.0))*vec2(.294,.553);
		float cloud=noise2(z)*.654+.213*noise2(z*2.088)+.133*noise2(z*3.778);
		tint=mix(tint,vec3(1.317,.863,.741),smoothstep(.513,.69,cloud)*.62);
		vec2 k=mat2(vec2(.933,.361),vec2(-.361,.933))*p*vec2(.728,.583);
		float h=hash(floor(k));
		vec2 f=abs(fract(k)-.5);
		float roof=1.-smoothstep(.28,.414,max(f.x,f.y));
		tint=mix(tint,vec3(.095,.137,.254),roof*h*(1.-smoothstep(.323,.587,cloud))*.293);
	}
	if(chapter==38){
		float h=.46*noise2(p*.683)+.23*noise2(p*1.163)+.31*noise2(p*.316);
		tint=mix(vec3(.126,.237,.497),vec3(.366,.638,.883),h);
		tint+=vec3(.343,.341,.382)*smoothstep(.573,.698,h);
	}
	if(chapter==39){
		float leaf=noise2(p*2.323);
		tint=mix(vec3(.019,.057,.054),vec3(.085,.191,.064),leaf);
		tint+=vec3(.017,.083,.07)*noise2(p*7.89);
	}
	if(chapter==40){
		vec2 q=abs(fract(p*vec2(.479,.358))-.5);
		float seam=1.-smoothstep(.487,.5,max(q.x,q.y));
		tint=vec3(.133,.203,.266)*(.69+.31*seam);
		float lane=1.-smoothstep(.0,.061,abs(p.y+11.43));
		float side=abs(p.x)-14.271;
		float paint=1.-smoothstep(.024,.067,abs(side+.681));
		float lamp=(1.-smoothstep(.074,.118,length(vec2(side,fract(p.y*.357)-.5))))*.473;
		tint+=vec3(.813,.566,.227)*lane;
		tint+=vec3(.076,.146,.196)*paint+vec3(.173,.542,.773)*lamp;
	}
	ALBEDO=OUTPUT_IS_SRGB?pow(tint,vec3(.73)):tint;
}
