shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never;

uniform float clock_time;
varying vec3 tint;
varying float phase;
varying vec2 local;

void vertex(){
	local=VERTEX.xy+vec2(.5);
	vec3 p=MODEL_MATRIX[3].xyz;
	phase=clock_time*1.73+p.x*2.51-p.z*1.628;
	float v=local.y;
	VERTEX.x+=v*(.21*sin(phase-v*5.629)+.078*sin(phase*1.483+v*11.3));
	VERTEX.z+=v*.203*cos(v*5.1-phase);
	tint=INSTANCE_CUSTOM.rgb;
}
void fragment(){
	float y=local.y;
	float x=local.x-.5;
	float drift=sin(y*11.31-phase*1.51);
	float fold=cos(y*7.3+phase*.76);
	float first=exp(-pow(abs(x+.117*drift)/(.081+.151*y),2.0));
	float second=exp(-pow(abs(x-.139*fold)/(.067+.112*y),2.0));
	float rise=smoothstep(.0,.136,y)*(1.-smoothstep(.32,.99,y));
	ALBEDO=tint;
	ALPHA=(first*.167+second*.137)*rise*(.82+.18*sin(phase-y*8.));
}

