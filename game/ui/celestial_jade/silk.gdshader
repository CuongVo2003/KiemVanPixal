shader_type canvas_item;
render_mode unshaded;
void fragment() {
	vec4 cloth=texture(TEXTURE,UV);
	float tide=UV.x+.016*sin(18.0*UV.y)+.011*cos(37.0*UV.y);
	COLOR=vec4(cloth.rgb*vec3(1.03,1.17,1.32),(1.-smoothstep(.58,1.,tide))*.98)*COLOR.a;
}
