shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
uniform bool lit = false;
uniform bool crystal = false;
varying vec3 pos;
void vertex(){
	pos=VERTEX;
	if(!crystal) VERTEX.y+=0.049*sin(TIME*2.0+VERTEX.x*.24);
}
void fragment(){
	float pulse=sin(TIME*2.0+pos.x*.21+pos.y*.8);
	float edge=pow(1.-abs(dot(normalize(NORMAL),VIEW)),2.);
	if(crystal){
		vec3 color=mix(vec3(.015,.093,.17),vec3(.053,.77,.72),clamp(pos.y*.75+.22,0.,1.));
		ALBEDO=color*(.45+abs(NORMAL.x)*.68+.26*edge)+vec3(.02,.31,.29)*edge;
		EMISSION=color*(.21+.07*pulse);
	}else{
		vec3 c=lit?vec3(.14,1.,.81):vec3(1.,.54,.14);
		ALBEDO=c*(.53+.17*pulse+edge*.22);
		EMISSION=c*(lit?1.18:.43);
	}
}
