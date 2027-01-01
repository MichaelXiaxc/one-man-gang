shader_type spatial;
render_mode cull_disabled;
uniform float bend;
uniform float draw;
uniform vec2 tip;
uniform vec2 ball;
uniform float load;
varying vec2 xy;
float height(vec2 p) {
    float arc=clamp(1.-p.x*p.x/11.8336,0.,1.);
    float y=clamp((p.y+4.841)/4.142,0.,1.);
    float offset=p.x-tip.x;
    float focus=exp(-.0756*offset*offset)*(1.-smoothstep(2.11,3.375,abs(p.x)));
    vec2 d=p-ball;
    return 1.745+.084*p.x+.101*(.5-y)-bend*focus*y*1.233-.203*arc*y*(1.-y)
        -.14*load*exp(-2.7*dot(d,d))+.027*cos(p.x*9.31)*y;
}
void vertex(){
    xy=VERTEX.xz;
    VERTEX.y=height(xy);
    vec2 eps=vec2(.045,0.);
    NORMAL=normalize(vec3(height(xy-eps)-height(xy+eps),.09,height(xy-eps.yx)-height(xy+eps.yx)));
}
void fragment(){
    vec2 uv=(xy-vec2(-3.375,-4.841))/vec2(6.75,4.142);
    float a=uv.x*10.;
    float ea=min(fract(a),1.-fract(a));
    float edge=smoothstep(.02,.12,ea);
    vec3 blue=vec3(.009,.29,.31);
    vec3 cream=vec3(.94,.648,.256);
    vec3 base=mix(blue,vec3(.018,.508,.488),step(1.,mod(a,2.)));
    base=mix(base,cream,.83*step(.808,uv.y)*step(uv.y,.853));
    base=mix(base,vec3(.71,.217,.038),step(.95,uv.y));
    base=mix(base,cream,.83*step(.965,uv.y));
    float seam=step(ea,.052)*step(.32,fract(uv.y*24.));
    base=mix(base,cream,.58*seam);
    ALBEDO=base*(.78+.22*edge)*(.89+.1*step(.28,fract(uv.y*80.)));
    ROUGHNESS=.47;
    SPECULAR=.41;
}
