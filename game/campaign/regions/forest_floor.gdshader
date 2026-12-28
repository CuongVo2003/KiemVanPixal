shader_type spatial;
render_mode cull_disabled;
#include "res://game/sunlight.gdshaderinc"
#include "res://game/ground_light.gdshaderinc"
uniform sampler2D earth: source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D turf: source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D paving: source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D moss: source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D contacts: repeat_disable, filter_linear;
uniform bool shore=false;
varying vec3 pos;
float hash(vec2 p){
	vec3 p3=fract(p.xyx*.1031);
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float n(vec2 p){
	vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
// Mirror alternate tiles to avoid seams at the boundaries of the illustrated swatches.
vec2 wrapped(vec2 p){return .01+.98*abs(fract(p*.5)*2.-1.);}
void vertex(){pos=VERTEX;}
void fragment(){
	vec2 p=(floor(pos.xz*52.)+.5)/52.;
	float big=n(p*.73);
	float medium=n(p*3.7);
	float fine=n(p*15.);
	float variation=big*.32+medium*.33+n(p*6.6)*.19+fine*.16;
	float lane=p.y-smoothstep(2.2,6.,abs(p.x))*.62*sin(p.x*.72);
	float path=abs(lane);
	path=min(path,length((p-vec2(10.4,.0))*vec2(.58,1.))-1.58);
	path=min(path,abs(p.x+5.17)+max(0.,p.y+.7)+.46);
	path=min(path,length((p-vec2(13.2,-2.64))*vec2(.84,.68))-.18);
	if(shore){
		path=min(abs(lane),length((p-vec2(-3.3,-2.8))*vec2(.79,.64))-.62);
		path=min(path,abs(p.x-7.45+.8*sin(p.y*.71))+.29+max(0.,p.y));
		path=min(path,length((p-vec2(7.55,-6.74))*vec2(.79,1.))-1.45);
	}
	float edge=smoothstep(.64,1.56,path+(variation-.5)*1.8);
	vec3 grass=mix(texture(turf,wrapped(p*.31)).rgb,texture(moss,wrapped(p*.49)).rgb,smoothstep(.21,.75,big)) * vec3(.63,.99,1.07);
	vec3 soil=texture(earth,wrapped(p*.24)).rgb*vec3(.93,.89,.75);
	vec3 rock=texture(paving,wrapped(p*.22)).rgb*vec3(.76,.91,.88);
	soil=mix(soil,rock,smoothstep(.46,.8,variation)*.58);
	vec3 base=mix(soil,grass,edge);
	float pockets=texture(contacts,(p+vec2(20.,12.))/vec2(44.,24.)).r;
	vec3 shade=mix(vec3(.52,.75,.87),vec3(1.1,1.09,.95),smoothstep(-.25,.46,sin(p.x*1.45+p.y*.6+big)*.5+variation*.63));
	base*=shade*dapple(pos)*ground_light(pos);
	ALBEDO=base*mix(vec3(1.),vec3(.19,.29,.34),pockets);
	ROUGHNESS=.94;
	SPECULAR=.14;
}
