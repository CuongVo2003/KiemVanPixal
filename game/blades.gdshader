shader_type spatial;
render_mode cull_disabled;
void vertex(){
	VERTEX.x+=COLOR.a*(sin(TIME*1.9+VERTEX.z*2.+VERTEX.x)*.052+.04);
	NORMAL=vec3(0.,1.,0.);
}
void fragment(){ALBEDO=COLOR.rgb*(.6+.55*COLOR.a);ROUGHNESS=1.;}