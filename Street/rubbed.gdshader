shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled;
uniform float inked[57];
uniform float edge;
uniform float failure;
uniform float scorch;
uniform float drying;
uniform float gleam;
varying vec2 g;
void vertex(){
    g=VERTEX.xz;
}
float rand(vec2 p){
    return fract(sin(dot(floor(p),vec2(33.62,73.12)))*474.27);
}
void fragment(){
    float jitter=rand(109.*g);
    float fib=rand(g*vec2(24.,113.));
    float xx=g.x+(jitter-.5)*.009;
    int k=clamp(int(floor(57.*(xx+6.77)/13.54)),0,56);
    float state=inked[k];
    float band=g.y+.153*g.x+.746;
    float cut=sin(band*64.+cos(xx*2.)*.727+sin(xx*1.217+band*8.)*2.);
    vec3 paint=COLOR.rgb;
    float wood=dot(paint,vec3(.33,.43,.24));
    vec3 c=mix(vec3(.43,.175,.085),vec3(.958,.687,.388),wood);
    c+=vec3(.041,.037,.032)*cut;
    if(state>.5){
        c=paint*vec3(.718,.532,.409)+vec3(.07,.042,.011);
        if(wood>.747)c=mix(c,vec3(.686,.384,.191),.56);
    }
    if(xx<=edge){
        vec3 paper=vec3(.994,.917,.742);
        if(state>1.5){
            c=paint;
            c=mix(c,vec3(1.,.96,.781),.167*max(0.,1.-abs(xx-gleam)*1.347));
        }
        else {
            c=mix(paper,c,.054);
            c-=vec3(.074,.082,.076)*smoothstep(edge-.217,edge,xx);
            if(state<.5 && failure>.0){
                c=mix(c,paint,.316*failure*max(0.,1.-abs(xx-scorch)*.673));
            }
        }
    }else if(state>1.5){
        c=mix(c,vec3(.392,.136,.074)+wood*vec3(.63,.621,.463),.73+.217*drying);
    }
    c+=(fib*.64+jitter*.36-.5)*.064;
    ALBEDO=pow(clamp(c,vec3(0.),vec3(1.)),vec3(2.2));
}
