shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float clock_time;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 a){return fract(sin(dot(a,vec2(41.29,57.133)))*791.334);}
float fish(vec2 q,float t){
	q.y+=q.x*.077*sin(5.*t+q.x*5.4);
	float body=length(q*vec2(2.32,4.96))-.971;
	float tail=max(abs(q.x-.451)-.137,abs(q.y)-.037-(q.x-.306)*.538);
	float fin=max(abs(q.x-.056)-.12,abs(q.y)-.194-.42*(q.x+.064));
	return 1.-smoothstep(-.04,.041,min(body,min(tail,fin)));
}
void fragment(){
	float t=clock_time;
	vec2 q=vec2(.803*p.x+.813*p.z,p.y);
	float beam=.5+.5*sin(q.x*3.19+q.y*1.48+.32*t+.833*sin(q.x*2.119+q.y*.76+t*.47));
	float caustic=.5+.5*cos(q.y*7.12+sin(q.x*3.13+t*.79));
	vec3 base=mix(vec3(.006,.043,.089),vec3(.018,.351,.327),.489*beam+.371*(1.-UV.y));
	base+=vec3(.018,.153,.193)*pow(beam,3.)*(1.-UV.y);
	base+=vec3(.012,.042,.073)*caustic;
	for(int i=0;i<3;i++){
		float k=float(i);
		vec2 row=(q+vec2(t*(.381+k*.113),.122*sin(t+k)))*vec2(.301,.651)+vec2(k*.307,.551*k);
		float id=hash(floor(row));
		vec2 point=(fract(row)-.5)*vec2(3.321,1.536);
		point+=vec2(.436,.282)*(id-.5);
		float shape=fish(point/(.517+id*.471),t+id*8.657);
		base=mix(base,vec3(.003,.028,.054),shape*(.474+.116*k));
	}
	vec2 bubbles=(q-vec2(0.,t*.411))*1.537;
	float roll=hash(floor(bubbles));
	float b=length(fract(bubbles)-.5);
	float bubble=(1.-smoothstep(.008,.03,abs(b-.07*roll)))*step(.42,roll);
	base+=vec3(.11,.216,.203)*bubble;
	float fade=min(UV.y,1.-UV.y);
	base*=.49+.51*smoothstep(.0,.154,fade);
	if(OUTPUT_IS_SRGB)base=pow(base,vec3(.58));
	ALBEDO=base;
}

