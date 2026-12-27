shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
void fragment(){
	float d=length((UV-.5)*vec2(1.,1.1));
	ALBEDO=vec3(.015,.026,.05);
	ALPHA=.54*(1.-smoothstep(.02,.5,d))+.33*(1.-smoothstep(.07,.228,d));
}