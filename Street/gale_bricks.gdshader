shader_type spatial;
render_mode diffuse_burley;
float tile(vec2 p){
	vec2 f=.5-abs(fract(p)-.5);
	return min(f.x,f.y);
}
float hash(vec2 p){return fract(sin(dot(p,vec2(21.917,73.451)))*2627.46);}
void fragment(){
	vec2 grid=UV*vec2(16.,5.45);
	grid.x+=.5*mod(floor(grid.y),2.);
	float edge=smoothstep(.0,.05,tile(grid));
	float h=hash(floor(grid));
	vec3 red=mix(vec3(.284,.038,.023),vec3(.651,.143,.048),h);
	float stripe=step(1.635,UV.y)*(1.-step(2.387,UV.y));
	vec3 color=mix(red,vec3(.737,.663,.492)*(.89+.13*h),stripe);
	color=mix(vec3(.137,.098,.091),color,.36+.64*edge);
	color*=.61+.39*smoothstep(.0,.441,UV.y);
	color*=1.-.31*smoothstep(2.681,3.37,UV.y);
	ALBEDO=OUTPUT_IS_SRGB?pow(color,vec3(.716)):color;
	ROUGHNESS=.789;
}
