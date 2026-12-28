#include "res://game/sunlight.gdshaderinc"
uniform sampler2D sprite : source_color,filter_nearest,repeat_disable;
uniform bool ash = false;
uniform vec4 tint : source_color = vec4(1.);
uniform float side=1.;
varying vec3 feet;
varying float object_height;

void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
	feet=MODEL_MATRIX[3].xyz;
	object_height=max(0.,VERTEX.y);
}
void fragment(){
	vec4 col=texture(sprite,UV);
	if(col.a<.05) discard;
	// Sample a vertical slice, not the inclined camera billboard. Turning
	// the camera must not move the boundary of a patch of sunlight.
	vec3 pos=feet+vec3(0.,object_height,0.);
	float sun=filtered_sun(pos);
	float hem=smoothstep(.58,.996,UV.y);
	float jade=(1.-smoothstep(.45,3.6,abs(feet.x-4.1)))*(1.-smoothstep(-1.95,1.55,feet.y));
	vec2 texel=1./vec2(textureSize(sprite,0));
	float key_edge=1.-texture(sprite,UV-texel*vec2(side,1.)).a;
	float fill_edge=1.-texture(sprite,UV+texel*vec2(side,-1.)).a;
	vec3 warm=vec3(.28,.164,.06)*key_edge*(1.-hem)*sun;
	vec3 cool=vec3(.036,.122,.124)*fill_edge*(.23+.77*jade);
	vec3 cloth=col.rgb*mix(vec3(1.03,1.,.984),vec3(.72,.81,.855),hem);
	cloth*=mix(vec3(.86,.958,1.025),vec3(1.046,1.008,.965),sun);
	vec3 reflected=vec3(.022,.119,.096)*jade*(.22+.78*hem);
	if(ash){
		float tone=dot(cloth,vec3(.45,.39,.16));
		cloth=vec3(.64,.82,.92)*tone;
	}
	ALBEDO=cloth*tint.rgb;
	EMISSION=(cloth*(vec3(.64,.698,.747)+reflected)+warm+cool)*tint.rgb;
	ALPHA=col.a*tint.a;
}
void light(){
	// Directional shadow visibility, lantern spill and sword flashes.
	float energy=LIGHT_IS_DIRECTIONAL?.39:.235;
	DIFFUSE_LIGHT+=energy*ATTENUATION*LIGHT_COLOR*.31831;
}
