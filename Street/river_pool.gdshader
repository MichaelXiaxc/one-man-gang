shader_type spatial;
render_mode diffuse_burley;
uniform float clock_time;
uniform vec2 size;
uniform vec2 fountain;
float ripple(vec2 p,float t){
	float r=length(p);
	float v=sin(18.*r-t*6.);
	return (.5+.5*v)*exp(-1.429*r);
}
void fragment(){
	vec2 q=(UV-.5)*size;
	vec2 d=q-fountain;
	float t=clock_time;
	float a=ripple(d-vec2(.918,0.),t);
	float b=ripple(d+vec2(.918,0.),t+.22);
	float caustic=cos(q.x*7.2+sin(t+q.y*11.))*cos(q.y*6.23+.72*cos(q.x*13.+t*.69));
	vec2 uv=(q+vec2(sin(t+q.y*7.1),cos(t*1.227+q.x*8.67))*.014)*3.18;
	vec2 tile=abs(fract(uv)-.5);
	float grout=smoothstep(.44,.497,max(tile.x,tile.y));
	float rim=max(abs(UV.x-.5),abs(UV.y-.5));
	vec3 base=mix(vec3(.018,.259,.317),vec3(.078,.549,.519),.372+.168*caustic+.236*grout);
	base*=1.-smoothstep(.39,.51,rim)*.391;
	vec3 glint=vec3(.446,.645,.673)*(a+b+.92*smoothstep(.782,.974,caustic)*.36);
	ALBEDO=base;
	EMISSION=glint;
	SPECULAR=.284;
	ROUGHNESS=.337;
}

