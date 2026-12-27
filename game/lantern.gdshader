shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
void fragment(){
	float d=length(UV-.5)*2.;
	ALBEDO=vec3(1.,.41,.07);
	ALPHA=(pow(max(0.,1.-d),3.)*.75+.07*(1.-smoothstep(.02,.5,d)))*(.94+.06*sin(TIME*4.2));
}