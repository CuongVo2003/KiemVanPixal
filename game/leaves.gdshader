shader_type spatial;
render_mode cull_disabled;
uniform sampler2D plant : source_color, filter_nearest_mipmap;
uniform float sway;
void vertex(){
	float stem=MODEL_MATRIX[3].x+MODEL_MATRIX[3].z;
	VERTEX.x+=sway*pow(1.-UV.y,2.)*sin(TIME*1.64+stem*2.+sin(stem));
	if(COLOR.a>.5){UV.x=1.-UV.x;}
	NORMAL=vec3(0.,.94,.34);
}
void fragment(){
	vec4 leaf=texture(plant,UV);
	if(leaf.a<.49){discard;}
	ALBEDO=leaf.rgb*COLOR.rgb*(.99-.34*UV.y);
	ROUGHNESS=.97;
	SPECULAR=.13;
}