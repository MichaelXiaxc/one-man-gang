shader_type spatial;
render_mode diffuse_burley,cull_disabled;
uniform float clock_time;
uniform vec3 cloth : source_color;
uniform vec3 seam : source_color;
uniform int pattern;
varying float luminance;
void vertex(){
	float u=UV.x;
	float v=UV.y;
	vec3 pin=MODEL_MATRIX[3].xyz;
	float phase=clock_time*1.823+pin.x*.759+pin.z*.627;
	float c=sin(u*19.1+.63*sin(phase+v*2.71));
	float w=v*v*(3.-2.*v);
	float fold=.025*c+.008*cos(u*47.);
	float billow=sin(phase-u*4.31+v*3.01);
	VERTEX.z+=fold*(.48+.52*w)+w*(.121+.093*billow);
	VERTEX.y+=v*(.019*c+.034*billow+.044*sin(u*3.1416));
	VERTEX.x+=w*(.042*cos(phase)+.022*billow);
	NORMAL.x-=.259*cos(u*19.1+.43*sin(phase+v*2.71));
	NORMAL=normalize(NORMAL);
	luminance=.946+.058*c+.057*billow*w;
}
float line(float v,float w){return 1.-smoothstep(w-.004,w+.004,abs(v));}
float inside(float v){return 1.-smoothstep(-.008,.008,v);}
void fragment(){
	vec2 q=UV-.5;
	float edge=max(abs(q.x),abs(q.y));
	vec2 cell=fract(UV*vec2(5.,4.))-.5;
	float radius=length(cell);
	float a=atan(cell.x,cell.y+.001);
	float motif;
	if(pattern==0){
		motif=line(abs(cell.x)+abs(cell.y)-.298,.074);
		motif=max(motif,inside(radius-.096));
	}else if(pattern==1){
		motif=inside(radius-.196-.091*cos(5.*a));
		motif*=1.-inside(radius-.064);
	}else{
		motif=line(radius-.274,.056);
		motif=max(motif,line(min(abs(cell.x),abs(cell.y)),.035)*inside(radius-.304));
	}
	float hem=max(line(edge-.388,.018),line(edge-.339,.006));
	float gold=max(line(edge-.423,.012),line(edge-.476,.017));
	float trim=max(motif*inside(edge-.323),hem);
	vec3 color=mix(cloth,seam,trim*.872);
	color=mix(color,vec3(.933,.481,.143),gold*.95);
	color*=luminance+.017*cos(UV.y*307.);
	ALBEDO=color;
	EMISSION=.071*color;
	ROUGHNESS=.87;
	SPECULAR=.15;
}

