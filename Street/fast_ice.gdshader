shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
varying vec3 flatpos;
void vertex(){ flatpos=VERTEX; }
float h(vec2 p){
    vec3 t=fract(p.xyx*vec3(.1031,.1137,.1049));
    t+=dot(t,t.yzx+31.32);
    return fract((t.x+t.y)*t.z);
}
float salt(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);
}
void fragment(){
    vec2 p=flatpos.xz;
    float r=salt(p*1.8);
    float f=.64*r+.23*salt(p*5.)+.13*salt(p*23.);
    float veins=smoothstep(.39,.425,f)*(1.-smoothstep(.425,.453,f));
    float spine=salt(p*vec2(6.,2.));
    float snow=smoothstep(.425,.72,f);
    vec3 ice=mix(vec3(.055,.52,.822),vec3(.32,.902,1.),r);
    ice=mix(ice,vec3(.81,.961,1.),snow);
    ice+=vec3(veins*.105+spine*.04);
    float shake=h(floor(p*59.));
    ice+=vec3((shake-.5)*.09);
    ALBEDO=ice;
    ROUGHNESS=mix(.22,.79,snow);
    SPECULAR=.28;
}
