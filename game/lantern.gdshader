shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
varying float flame;
void vertex(){
	vec3 core=MODEL_MATRIX[3].xyz;
	flame=.97+.033*sin(TIME*3.7+core.x*1.6)+.019*sin(TIME*7.8+core.z);
	// Offset toward the lens so the glow clears the silk shell at every pitch.
	core+=INV_VIEW_MATRIX[2].xyz*.28;
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],vec4(core,1.));
}
void fragment(){
	vec2 d=(UV-.5)*2.;
	float r=length(d);
	float paper=1.-smoothstep(.01,.39,length(d*vec2(1.32,.88)));
	float aura=pow(max(0.,1.-r),2.45);
	ALBEDO=mix(vec3(1.,.265,.056),vec3(1.,.66,.21),paper);
	ALPHA=(.45*paper+.38*aura)*flame;
}
