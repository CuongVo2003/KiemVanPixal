shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grove: source_color,filter_nearest_mipmap;
uniform float shade;
void vertex(){
	float tip=pow(clamp(1.-UV.y,0.,1.),2.);
	VERTEX.x+=.082*tip*sin(TIME*.96+MODEL_MATRIX[3].x+UV.x);
}
void fragment(){
	vec4 leaf=texture(grove,UV);
	float fringe=min(leaf.r,leaf.b)-leaf.g;
	if(leaf.a<.5 || fringe>.035) discard;
	ALBEDO=leaf.rgb*vec3(.7,.8,.82)*shade*(1.-.36*UV.y);
}