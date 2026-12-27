shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 tint;
void vertex(){
	float k=fract(INSTANCE_CUSTOM.x+TIME*(.091+.065*INSTANCE_CUSTOM.y));
	float a=INSTANCE_CUSTOM.z*31.+TIME*1.65;
	vec3 center=MODEL_MATRIX[3].xyz;
	center+=vec3(k*2.5+.38*sin(a),.025+(1.-k)*5.52+.12*sin(a*1.56),.43*cos(a*.76));
	vec2 p=VERTEX.xy*length(MODEL_MATRIX[0].xyz)*smoothstep(0.,.07,k)*(1.-smoothstep(.89,1.,k));
	p.y*=.6+.4*sin(a*2.);
	VERTEX.xy=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*p;
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],vec4(center,1.));
	tint=mix(vec3(1.,.57,.58),vec3(1.,.87,.72),INSTANCE_CUSTOM.z);
	tint=mix(tint,vec3(.84,.86,.45),INSTANCE_CUSTOM.w)*(.9+.1*cos(a));
}
void fragment(){
	if(dot(UV-.5,UV-.5)>.24) discard;
	ALBEDO=tint;
}