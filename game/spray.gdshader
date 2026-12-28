shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
void fragment(){
	vec2 p=UV*2.-1.;
	float mist=0.;
	for(int i=0;i<4;i++){
		float phase=fract(TIME*.61+float(i)*.25);
		vec2 plume=p-vec2(.47*sin(float(i)*6.9+TIME),.48-phase*.95);
		mist+=sin(phase*3.14159)*(1.-smoothstep(.04,.36+phase*.58,length(plume)));
	}
	ALBEDO=vec3(.68,.92,.93);
	ALPHA=.39*mist*(1.-smoothstep(.42,.98,length(p)));
}
