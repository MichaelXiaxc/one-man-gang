shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;
uniform float clock_time;
uniform float phase:hint_range(0.0,1.0);
uniform vec3 sunny:source_color;
uniform vec3 dark:source_color;
uniform float brightness=1.;
float mark(vec2 p,vec2 c,float d){
	return 1.-smoothstep(d-.027,d+.014,length(p-c));
}
void fragment(){
	vec2 p=(UV*2.-1.)*1.021;
	p=mat2(vec2(.967,.255),vec2(-.255,.967))*p;
	float r=length(p);
	float aa=max(.008,.72*fwidth(r));
	float limb=sqrt(max(.0,1.-p.y*p.y));
	float sun=smoothstep(-aa,aa,p.x-(1.-2.*phase)*limb);
	float paper=.013*sin(152.*p.y+cos(6.*p.x))+.015*cos(p.x*85.23+p.y*38.);
	float spots=mark(p,vec2(.237,-.471),.137)+mark(p,vec2(.431,-.624),.068)+mark(p,vec2(.572,.327),.194);
	spots+=mark(p,vec2(-.393,.227),.193)+mark(p,vec2(-.58,.39),.088);
	vec3 light=sunny*(1.123-.162*r*r+paper-.109*spots+.022*sin(1.71*clock_time))*brightness;
	vec3 ink=dark*(1.+.113*spots)+.027*sunny*pow(min(r,1.),5.);
	ALBEDO=mix(ink,light,sun);
	ALPHA=1.-smoothstep(1.-aa,1.+aa,r);
}
