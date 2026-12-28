shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
#include "res://game/sunlight.gdshaderinc"
varying float visibility;
void vertex(){
	vec4 seed=INSTANCE_CUSTOM;
	float t=TIME*(.32+.43*seed.x)+seed.y*6.28318;
	vec3 p=MODEL_MATRIX[3].xyz;
	p+=vec3(.36*sin(t),.22*sin(t*1.23),.31*cos(t*.9));
	float d=length(p-INV_VIEW_MATRIX[3].xyz);
	visibility=smoothstep(.4,.96,filtered_sun(p))*(.32+.24*sin(t*2.7));
	visibility*=smoothstep(4.,9.,d)*(1.-smoothstep(32.,43.,d));
	VERTEX.xy*=.036+.067*seed.z;
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],vec4(p,1.));
}
void fragment(){
	float d=length(UV-.5);
	ALBEDO=vec3(1.,.8,.43);
	ALPHA=visibility*(.23*(1.-smoothstep(.0,.5,d))+.77*(1.-smoothstep(.04,.19,d)));
}
