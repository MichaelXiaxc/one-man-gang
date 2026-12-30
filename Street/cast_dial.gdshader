shader_type spatial;
render_mode unshaded, cull_disabled;
// The second hand and twenty-four lamps share a dial. No engine TIME:
// pausing or reversing a recording always shows its original indication.
uniform vec4 tint : source_color;
uniform float left : hint_range(0.,1.);
uniform float shimmer : hint_range(0.,1.);
const float TWOPI = 6.283185307;
void fragment() {
	vec2 xy=UV*2.-1.;
	float radius=length(xy);
	if(radius<.807 || radius>.985) discard;
	float angle=fract(atan(xy.x,-xy.y)/TWOPI+1.);
	float zone=fract(angle*24.);
	float major=step(fract(angle*8.),.33333);
	float dash=step(.087,zone)*step(zone,.913)*step(.855-.016*major,radius)*step(radius,.94+.012*major);
	float on=step(angle,left);
	float tip=(1.-smoothstep(.002,.011,abs(angle-left)))*step(.832,radius)*step(radius,.965);
	float rim=step(.967,radius)+step(radius,.817);
	vec3 metal=vec3(.012,.016,.045);
	vec3 lamp=mix(vec3(.085,.102,.171),tint.rgb*(1.3+.5*shimmer),on);
	vec3 c=mix(metal,lamp,dash);
	c+=tint.rgb*(.25+.29*shimmer)*rim+vec3(tip*1.75);
	ALBEDO=c;
}
