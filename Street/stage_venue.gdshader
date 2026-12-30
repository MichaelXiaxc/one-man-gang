shader_type spatial;
render_mode diffuse_burley;

// The last four venues use their own materials, separate from the earlier cases.
uniform int chapter = 13;
uniform float clock_time;
uniform float warning;
uniform float split;
uniform vec3 primary : source_color;
uniform vec3 secondary : source_color;
uniform vec3 trim : source_color;
uniform vec3 ticker : source_color;
uniform vec2 centre;
uniform bool outside = false;
varying vec2 p;

void vertex(){
    p=(MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

float hash(vec2 a) {
    vec3 u=fract(a.xyx*vec3(.1195,.1815,.1321));
    u+=dot(u,u.zxy+19.19);
    return fract((u.x+u.y)*u.z);
}
float wash(vec2 a) {
    vec2 b=floor(a);
    vec2 f=smoothstep(vec2(0.),vec2(1.),fract(a));
    return mix(mix(hash(b),hash(b+vec2(1,0)),f.x),mix(hash(b+vec2(0,1)),hash(b+1.),f.x),f.y);
}
float sheen(vec2 a,vec2 r) {
    vec2 d=a/r;
    return 1./(1.+dot(d,d)*1.6);
}
float edge(vec2 a) {
    vec2 d=.5-abs(fract(a)-.5);
    return min(d.x,d.y);
}
float band(float d,float w) {
    return 1.-smoothstep(.55*w,w,abs(d));
}
float scuffs(vec2 c,float wear) {
    // A few broken arcs left by hard casters turning close to the column.
    float a=atan(c.y,c.x);
    float r=length(c*vec2(1.,.83));
    float scrape=band(r-1.06,.048)+band(r-1.184,.024);
    float outer=band(r-1.75,.049)+band(r-1.624,.019);
    float dry=wash(c*vec2(5.7,3.2));
    float mark=scrape*band(a+.213,.87)+outer*band(a-.55,.73);
    return mark*smoothstep(.271,.57,.63*dry+.37*wear);
}
float tyre(vec2 c,float wear){
    float off=abs(c.y+.048*sin(c.x*.93))-.614;
    float dry=wash(c*vec2(.428,5.11))*.8+.2*wear;
    float tread=.25*step(.36,fract(c.x*5.14+c.y*.84));
    return (band(off,.197)*(.74+tread)+.21*band(off-.142,.036))*smoothstep(.228,.69,dry);
}
void fragment(){
    vec2 q=p-vec2(-.05,.345);
    vec2 rim=vec2(12.60,7.775)-abs(q);
    float border=min(rim.x,rim.y);
    float t=clock_time;
    vec3 base=primary;
    vec3 light=vec3(0.);
    float grain=hash(floor(p*61.));
    float smoothness=.7;
    float fog=wash(p*.38);
    vec2 g=p;
    if(outside) {
        base=vec3(.014,.018,.043)*(.57+fog);
        if(chapter==13){
            // Distant strips of tenement windows in the alleys below.
            g=p*vec2(1.63,2.47);
            float on=step(.57,hash(floor(g)));
            vec2 a=abs(fract(g)-.5);
            vec3 col=mix(vec3(.031,.17,.32),vec3(.30,.089,.038),step(.63,hash(floor(g)+11.)));
            light=col*on*step(a.x,.31)*step(a.y,.21)*.47 + vec3(.004,.007,.029);
        }else if(chapter==15){
            // Amber sandstone ledges fading to a purple canyon floor.
            float mesa=wash(p*vec2(1.,2.58)+wash(p*2.)*.67);
            base=mix(vec3(.069,.016,.037),vec3(.21,.053,.061),floor(mesa*6.)/6.);
            light=vec3(.035,.006,.014)*mesa;
        }else{
            light=ticker*.065*exp(-abs(border)*1.8);
        }
    }else{
        if(chapter==13){
            // Wet flagstones, broken specular reflections in the neon pools.
            g=(p+vec2(.5,.7))*vec2(.77,1.37);
            g.x+=floor(g.y)*.5;
            float tile=hash(floor(g));
            float damp=wash(p*.92+fog*.33)*.66+wash(p*vec2(1.3,3.1))*.34;
            float streak=wash(p*vec2(1.79,21.)+vec2(.03*t,0.)+fog);
            base=mix(primary,secondary,tile*.8)*(.89+.23*grain);
            base*=.57+.43*smoothstep(.004,.027,edge(g));
            float pools=smoothstep(.47,.59,damp);
            float ripples=(.34+streak)*(.24+pools*.65);
            vec3 rose=vec3(.26,.007,.067);
            vec3 cyan=vec3(.002,.155,.161);
            light+=ripples*(rose*sheen(p-vec2(11.43,1.03),vec2(2.61,5.3))
                + vec3(.23,.063,.012)*sheen(p-vec2(-9.4,-3.6),vec2(3.71,3.84))
                + cyan*sheen(p-vec2(3.92,-5.89),vec2(4.1,5.72)));
            light+=.084*cyan*pools;
            smoothness=.71-.41*pools;
        }else if(chapter==14){
            // Radial marquetry with a twenty-four pointed brass compass rose.
            vec2 c=p-centre;
            float r=length(c);
            float a=atan(c.y,c.x);
            float wedge=abs(fract(a*3.81972)-.5);
            vec2 xy=mat2(vec2(.53,.53),vec2(-.53,.53))*c;
            float vein=wash(xy*1.22+fog*5.);
            base=primary*(.82+vein*.26+.092*hash(floor(xy)));
            base*=.82+.18*smoothstep(.0,.018,edge(xy));
            float medallion=step(.76,r)*step(r,5.12);
            base=mix(base,secondary*(.82+.21*vein),medallion*(.28+.46*step(.64,wedge*1.7+r*.131)));
            float ann=band(r-5.24,.05)+band(r-5.09,.092)+band(r-4.59,.034)+band(r-.82,.042);
            float filigree=band(wedge*1.81+r*.256-1.17,.036)*medallion;
            base=mix(base,trim,clamp(ann+filigree,0.,1.)*.79);
            base=mix(base,secondary,.71*step(border,.81));
            base=mix(base,trim,.83*max(band(border-.36,.06),band(border-.79,.038)));
            float edge_flower=step(border,.64)*step(.48,border)*step(.51,fract((p.x+p.y)*2.45));
            base+=trim*edge_flower*.47;
            float old_marks=scuffs((p-vec2(-5.611,-3.267))*vec2(-1.,1.),grain)
                +scuffs((p-vec2(5.462,.871))*vec2(1.,-1.),grain);
            base*=1.-.48*old_marks;
            smoothness=.39;
        }else if(chapter==15){
            g=p/vec2(3.2,2.63);
            float lane=1.-smoothstep(1.61,1.89,abs(p.y-3.48));
            base=mix(primary,secondary,.24+.33*fog);
            base=mix(base,vec3(.063,.072,.095),lane*.95);
            base*=1.-.52*tyre(p-vec2(0.,3.48),grain)*lane;
            float dust=wash(p*vec2(.67,1.33)+1.34*fog);
            base*=.9+.16*grain+.083*wash(p*13.);
            base=mix(base,vec3(.46,.21,.084),smoothstep(.59,.89,dust+grain*.041)*mix(.53,.15,lane));
            base*=.89+.11*smoothstep(.001,.014,edge(g));
            base=mix(base,trim,.84*band(abs(p.y-3.48)-1.47,.061));
            float worn=step(.431,fract((p.x-.22)*.39))*(.51+.21*grain)
                *smoothstep(.19,.49,wash(p*6.69)+.15*grain);
            base=mix(base,vec3(.61,.59,.54),worn*band(p.y-3.48,.083));
            if(p.y<-.93){
                vec2 deck=(p+vec2(.74,.4))*vec2(.56,1.05);
                base=mix(vec3(.302,.195,.129),vec3(.42,.32,.24),.46*hash(floor(deck)));
                base*=.71+.29*smoothstep(.002,.023,edge(deck));
                base*=.88+.15*fog+.13*grain;
                base*=1.-.36*band(length(abs(fract(deck)-.5)-vec2(.449,.421)),.03);
                base*=1.-.39*band(p.y+1.17,.25);
            }
            light+=vec3(.085,.023,.013)*smoothstep(3.,13.,p.x);
            smoothness=.93;
        }else{
            // Glazed tile with brass interlocking fans and cream platform bands.
            g=(p+vec2(.18,.14))*vec2(.72,.92);
            vec2 ab=abs(fract(g)-.5);
            float seam=smoothstep(.002,.016,edge(g));
            float fan=length(ab*vec2(1.,.83));
            float ring=band(fan-.617,.025)+band(fan-.574,.014);
            base=mix(primary,secondary,.34*hash(floor(g))+.25*step(.48,fan));
            base*=.82+wash(p*.91+fog*2.)*.34;
            base+=trim*(ring*.21+.1*step(.63,fan));
            base*=.48+.52*seam;
            base=mix(base,trim,.65*max(band(border-.39,.036),band(border-.52,.036)));
            if(p.y>1.65){
                float lane=1.-smoothstep(1.33,1.43,abs(p.y-4.54));
                base=mix(base,vec3(.032,.056,.089),.68*lane);
                base*=1.-.43*tyre(p-vec2(0.,4.54),grain)*lane;
                float side=abs(abs(p.y-4.54)-1.27);
                base=mix(base,trim,.75*band(side,.048));
                base+=trim*.32*band(side-.134,.051)*step(.52,fract(p.x*3.47));
            }
            smoothness=.47;
            light+=vec3(.03,.118,.099)*sheen(p-vec2(11.3,-3.1),vec2(1.84,5.42));
        }
        base*=.97+.071*grain;
        base*=.62+.38*smoothstep(.0,.82,border);
        light+=vec3(.005,.13,.086)*sheen(p-vec2(-8.25,6.22),vec2(2.,1.26));
        if(warning>.1){
            vec3 siren=mix(vec3(.07,.002,.013),vec3(.002,.025,.084),smoothstep(-.66,.66,-sin(t*12.)));
            light+=siren*sheen(p-vec2(-8.93,3.45),vec2(3.46,4.41));
        }
    }
    ALBEDO=base;
    EMISSION=light;
    ROUGHNESS=smoothness;
    SPECULAR=.23;
}

