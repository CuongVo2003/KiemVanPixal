shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D sprite : source_color,filter_nearest,repeat_disable;
uniform vec4 tint : source_color = vec4(1.);
uniform float side = 1.;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	vec4 col=texture(sprite,UV);
	if(col.a<.05) discard;
	vec2 step_uv=1./vec2(textureSize(sprite,0));
	float edge=1.-texture(sprite,UV-step_uv*vec2(side,1.)).a;
	float lower=smoothstep(.5,.99,UV.y);
	vec3 bounce=mix(vec3(1.04,1.,.96),vec3(.72,.82,.87),lower);
	ALBEDO=(col.rgb*bounce+vec3(.32,.2,.08)*edge*(1.-lower))*tint.rgb;
	ALPHA=col.a*tint.a;
}