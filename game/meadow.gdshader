shader_type spatial;
render_mode cull_disabled;
#include "res://game/sunlight.gdshaderinc"
#include "res://game/ground_light.gdshaderinc"
uniform sampler2D earth: source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D turf: source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D paving: source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D moss: source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D contacts: repeat_disable, filter_linear;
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
	float lane=p.y-.63*sin((p.x-3.)*.51);
	float road=abs(lane);
	road=min(road,length((p-vec2(-3.4,-1.))*vec2(.72,1.))-.58);
	road=min(road,length((p-vec2(11.,.1))*vec2(.67,1.))-1.65);
	road=min(road,abs(p.x+9.5)+max(0.,p.y)*.7+.27);
	road=min(road,abs(p.x-8.1)+max(0.,p.y+3.45));
	road=min(road,abs(p.x+4.74)+max(0.,1.-p.y));
	road=min(road,abs(p.x+1.)+max(0.,p.y+1.));
	float bank=abs(p.x-3.-.58*sin(p.y*.63));
	float irregular=variation-.5;
	float border=road+irregular*1.64;
	float edge=smoothstep(.91,1.45,border);
	edge=max(edge,smoothstep(.1,.98,max(p.x-15.25,-p.x-12.24)+irregular*.89));
	vec3 soil=texture(earth,wrapped(p*.29+.48)).rgb;
	soil=mix(vec3(.69,.52,.33),soil,.72)*vec3(.96,1.,1.075);
	vec3 meadow=texture(turf,wrapped(p*.33+.19)).rgb*vec3(.83,1.05,1.15);
	vec3 litter=texture(moss,wrapped(p*.38-.3)).rgb*vec3(.78,.99,1.24);
	float canopy=smoothstep(1.75,2.85,border+big*.7+(1.-smoothstep(2.0,3.3,bank))*.87);
	vec3 grass=mix(meadow,litter,canopy*.87);
	vec3 base=mix(soil,grass,edge);
	float path=min(abs(lane)+max(0.,p.x-6.5)*.48,abs(p.x+4.85)+max(0.,p.y+1.6));
	path+=smoothstep(12.42,13.98,-p.x)*1.5;
	float wear=path+irregular*1.9+.43*n(p*.98)-.27;
	vec3 slab=texture(paving,wrapped(vec2(.246*p.x,.32*p.y)+.36)).rgb;
	float cobbles=(1.-smoothstep(.5,.88,wear))*smoothstep(2.28,2.77,abs(p.x-3.));
	cobbles*=smoothstep(.08,.26,variation-.12*big);
	base=mix(base,slab*vec3(.88,.92,.94),cobbles*.94);
	float wet=1.-smoothstep(-.31,.025,pos.y+.06*irregular);
	base=mix(base,litter*vec3(.51,.78,1.14),wet);
	float pockets=texture(contacts,(p+vec2(20.,12.))/vec2(44.,24.)).r;
	base*=dapple(pos)*ground_light(pos);
	ALBEDO=base*mix(vec3(1.),vec3(.24,.32,.42),pockets);
	ROUGHNESS=mix(.93,.45,wet);
	SPECULAR=.19;
}
