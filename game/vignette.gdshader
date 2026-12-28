shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture,repeat_disable,filter_linear_mipmap;
uniform float shelter=0.;
uniform float battle=0.;

void fragment(){
	// The focus pass runs on opaque geometry. Always sample the composite
	// at full resolution here so that silhouettes and sword arcs stay crisp.
	vec2 p=UV-vec2(.5,.47);
	float edge=smoothstep(.115,.56,dot(p,p));
	vec3 col=textureLod(scene,SCREEN_UV,0.).rgb;
	vec3 glow=textureLod(scene,SCREEN_UV,3.25).rgb;
	vec3 halo=textureLod(scene,SCREEN_UV,5.25).rgb;
	float value=dot(col,vec3(.299,.587,.114));
	float bright=smoothstep(.36,.9,value);
	float shadow=1.-smoothstep(.065,.57,value);
	float shoulder=smoothstep(.65,1.,value);
	float sun=1.-smoothstep(.06,.66,length((UV-vec2(.21,-.09))*vec2(1.24,1.)));
	col=mix(vec3(value),col,.955-.055*shoulder);
	col=col*1.072-.033;
	col*=mix(vec3(.95,1.012,1.04),vec3(1.038,1.009,.957),bright);
	col+=shadow*vec3(.0,.014,.029)+bright*vec3(.02,.004,-.011);
	// Protect the deep ink values. Keep soft light off the red wind-up cue.
	float diffusion=(1.-battle*.54)*smoothstep(.05,.64,value);
	col+=max(glow-.6,vec3(0.))*vec3(.235,.196,.148)*diffusion;
	col+=max(halo-.55,vec3(0.))*vec3(.13,.123,.106)*diffusion;
	col+=sun*sun*vec3(.105,.079,.038)*(1.-.82*shelter);
	col+=shelter*shadow*vec3(.013,.036,.041);
	col-=.47*max(col-.88,vec3(0.));
	col=mix(col,vec3(.028,.078,.106),edge*(.46-.1*battle));
	col*=1.-.18*smoothstep(.77,1.,UV.y);
	COLOR=vec4(col,1.);
}
