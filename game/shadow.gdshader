shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float lift=0.;
uniform float strength=1.;
void fragment(){
	float rise=smoothstep(.01,.41,lift);
	vec2 p=(UV-.5)*vec2(1.,1.1);
	float d=length(p);
	float core=1.-smoothstep(.025,.195+.055*rise,d);
	float soft=1.-smoothstep(.03,.49,d);
	ALBEDO=vec3(.015,.034,.049);
	ALPHA=strength*(soft*(.49-.17*rise)+core*(.39-.27*rise));
}
