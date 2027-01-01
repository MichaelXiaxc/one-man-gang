shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float clock_time;

// A perforated negative stretched across a cantilever. The tint alone
// marks the protected area when an actor walks behind the metal ribs.
void fragment(){
	vec2 f=UV-.5;
	float edge=abs(f.y);
	float stock=smoothstep(.426,.445,edge);
	float cell=abs(fract(UV.x*24.)-.5);
	float perforation=(1.-smoothstep(.219,.296,cell))*(1.-smoothstep(.013,.02,abs(edge-.465)));
	float frame=smoothstep(.47,.495,abs(fract(UV.x*4.)-.5));
	float thread=smoothstep(.874,.999,.5+.5*sin(UV.y*124.+.83*sin(UV.x*4.1+clock_time*.764)));
	vec3 tint=mix(vec3(.061,.119,.187),vec3(.144,.292,.346),UV.y+.15*thread);
	tint=mix(tint,vec3(.037,.046,.077),max(stock,frame));
	tint+=vec3(.257,.344,.438)*(1.-smoothstep(.0,.027,abs(edge-.412)));
	ALBEDO=OUTPUT_IS_SRGB?pow(tint,vec3(.677)):tint;
	ALPHA=(.419+.28*stock+.08*thread+.142*frame)*(1.-perforation);
}

