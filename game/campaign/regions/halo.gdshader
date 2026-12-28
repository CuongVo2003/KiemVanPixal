shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never,shadows_disabled;
uniform bool lit = false;
uniform bool mantle = false;
void fragment(){
	vec2 p=UV*2.-1.;
	float d=length(p);
	float a=atan(p.y,p.x);
	float t=TIME*.24;
	float haze=pow(max(0.,1.-d),2.);
	float marks=step(.84,cos(48.*a+t*5.))*smoothstep(.56,.575,d)*(1.-smoothstep(.62,.63,d));
	float ring=1.-smoothstep(.004,.012,abs(d-.64));
	float echo=1.-smoothstep(.004,.014,abs(d-.54));
	float shine=(.6+.4*sin(TIME*1.66))*haze;
	float k=mantle?.18:.48;
	ALBEDO=lit?vec3(.19,.96,.91):vec3(1.,.64,.28);
	ALPHA=(marks*.4+ring*.49+echo*(.33+.21*sin(a*5.-t*6.)))*k+shine*(lit?.31:.58);
}
