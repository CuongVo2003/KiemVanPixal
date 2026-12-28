shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform vec3 origin;
varying vec3 local_p;
void vertex(){
	local_p=VERTEX-origin;
}
void fragment(){
	vec2 p=floor(local_p.xy*60.)/60.;
	float f=sin(7.*p.y+sin(17.*p.x)+TIME*.7)*.018;
	float edge=length(vec2(p.x*1.24,(p.y-.42)*.79))+f;
	float rim=smoothstep(.48,1.03,edge);
	float mist=exp(-3.*max(.0,p.y+f*2.));
	float fold=sin(12.*p.x+sin(7.*p.y+p.x)*.49)+.4*sin(31.*p.x+8.*p.y);
	vec3 rock=vec3(.013,.048,.044)*(.94+.26*fold);
	vec3 dark=vec3(.0027,.009,.013);
	ALBEDO=mix(dark,rock,rim)+vec3(.013,.092,.089)*mist*(1.+f*9.);
}
