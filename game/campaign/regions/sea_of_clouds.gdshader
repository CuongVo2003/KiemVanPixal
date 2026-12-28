shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
uniform sampler2D stone: repeat_enable,filter_linear_mipmap;
varying vec2 plane;
void vertex(){
	plane=VERTEX.xz;
}
void fragment(){
	vec2 drift=vec2(TIME*.008,TIME*.003);
	float wave=texture(stone,plane*vec2(.038,.12)+drift).r;
	float detail=texture(stone,plane*.09-drift*.52).g;
	float fog=smoothstep(.23,.73,wave*.77+detail*.23+.1*sin(plane.y*1.27+wave*5.));
	ALBEDO=mix(vec3(.18,.38,.43),vec3(.88,.96,.85),fog);
}
