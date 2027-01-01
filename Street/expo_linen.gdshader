shader_type spatial;
render_mode diffuse_burley,cull_disabled;

uniform float clock_time;
uniform vec2 draft=vec2(.75,0.);
varying vec3 paint;
varying float design;
varying float fold;

void vertex(){
	vec3 pin=MODEL_MATRIX[3].xyz;
	float t=clock_time;
	float u=UV.x;
	float v=UV.y;
	float phase=pin.x*.819+pin.z*.353-t*(1.58+abs(draft.x)*.99);
	float weight=v*v*(3.-2.*v);
	float push=draft.x*(.204+.099*sin(phase)+.06*sin(phase*1.76-u*2.17));
	float ripple=sin(u*14.+v*3.2+phase*1.22);
	float flutter=cos(u*4.721+phase*1.45+v*4.2);
	VERTEX.x+=weight*(push+.033*ripple);
	VERTEX.z+=weight*(.092*ripple+.107*flutter+.156*abs(draft.x)+.238*draft.y);
	VERTEX.y+=weight*(.041*flutter+.047*ripple+.101*abs(push));
	NORMAL.x-=cos(u*14.+v*3.2+phase*1.22)*.51*weight;
	NORMAL.y+=weight*flutter*.17;
	NORMAL=normalize(NORMAL);
	paint=INSTANCE_CUSTOM.rgb;
	design=INSTANCE_CUSTOM.a*255.;
	fold=ripple;
}
float band(float v,float w){return 1.-smoothstep(w-.008,w+.006,abs(v));}
void fragment(){
	int pattern=int(round(design));
	vec3 color=paint;
	vec3 cream=vec3(.95,.846,.671);
	float thread=band(UV.y-.92,.025)+band(UV.y-.848,.012);
	if(pattern==0){
		color=mix(color,cream,thread*.89);
	}else if(pattern==1){
		color=mix(color,cream,smoothstep(.46,.51,fract(UV.y*5.))*.84);
	}else if(pattern==2){
		float sun=1.-smoothstep(.138,.15,length(UV-vec2(.5,.414)));
		color=mix(color,cream,sun);
		color=mix(color,vec3(.96,.405,.035),sun*step(.446,UV.y));
	}else if(pattern==3){
		float plaid=band(fract(UV.x*4.)-.5,.093)+band(fract(UV.y*4.)-.5,.096);
		color=mix(color,cream,min(1.,plaid*.5));
	}else{
		color=mix(color,cream,band(UV.y-.106,.043)*.75);
	}
	ALBEDO=color*(.946+.061*fold);
	EMISSION=color*.088;
	ROUGHNESS=.91;
	SPECULAR=.18;
}

