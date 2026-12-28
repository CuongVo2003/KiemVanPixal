shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
#include "res://game/sunlight.gdshaderinc"
#include "res://game/ground_light.gdshaderinc"
uniform sampler2D timber : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D tile : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D lime : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D slate : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D door : source_color, repeat_disable, filter_nearest_mipmap;
uniform sampler2D lattice : source_color, repeat_disable, filter_nearest_mipmap;
uniform sampler2D cloud : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D masonry : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D paving : source_color, repeat_enable, filter_nearest_mipmap;
uniform bool cavern = false;
uniform float reveal = 0.;
uniform vec2 focus_uv;
varying vec3 world;
varying vec3 n;
varying flat int kind;
void vertex(){
	world=VERTEX;
	n=abs(NORMAL);
	kind=int(UV2.x+.5);
	if(kind==10) VERTEX.x+=.083*smoothstep(.4,5.,VERTEX.y)*sin(TIME*1.34+world.z*.81);
}
void fragment(){
	if(reveal>0. && !IN_SHADOW_PASS){
		vec2 local=(SCREEN_UV-focus_uv)*vec2(1.7778,1.);
		float screen_dist=length(vec2(local.x,max(abs(local.y)-.051,0.)));
		float threshold=fract(52.982*fract(dot(floor(FRAGCOORD.xy*.5),vec2(.06711,.00584))));
		if(screen_dist<reveal*(.087+threshold*.058)) discard;
	}
	vec3 base=COLOR.rgb;
	float rough=.86;
	vec3 glow=vec3(0.);
	if(kind==0 || kind==12){
		vec3 grain=texture(timber,UV*vec2(.46,.7)).rgb;
		vec3 patina=base*(.48+grain*vec3(1.07,1.63,2.1));
		base=mix(patina,grain,.22);
		if(kind==12){
			float board=floor((world.x-.2)*5.);
			float dye=fract(sin(board*16.37)*437.21);
			base=mix(grain,vec3(.54,.315,.19),.32)*vec3(1.12,1.21,1.28)*(.82+.29*dye);
			float center=abs(fract((world.x-.2)*5.)-.5);
			base*=1.-.59*smoothstep(.398,.5,center);
			base*=1.-.27*smoothstep(.84,1.22,abs(world.z));
		}
		rough=.73;
	}else if(kind==1){
		vec3 t=texture(tile,UV).rgb;
		base=t*vec3(.92,1.02,1.08)*(.82+COLOR.r);
		rough=mix(.78,.39,smoothstep(.15,.54,t.g));
	}else if(kind==2){
		vec2 face=vec2(world.x+world.z,-world.y);
		base*=texture(lime,face*.55).rgb*vec3(1.,1.09,1.15);
		base*=.72+.28*smoothstep(.36,1.3,world.y);
	}else if(kind==3 || kind==7){
		vec2 face=vec2(world.x+world.z,-world.y);
		if(kind==7){
			base=texture(masonry,face*.63).rgb*1.18;
			float damp=1.-smoothstep(-2.32,.1,world.y+texture(slate,face*.55).r*.77);
			base*=mix(vec3(1.),vec3(.43,.72,.63),damp);
		}else{
			// Triplanar projection keeps strata continuous across the rounded sides.
			vec3 w=n*n;
			w/=max(.001,w.x+w.y+w.z);
			vec3 p=world*1.02;
			vec3 stone=texture(slate,p.zy).rgb*w.x+texture(slate,p.xz).rgb*w.y+texture(slate,p.xy).rgb*w.z;
			float wet=1.-smoothstep(-2.52,-1.87,world.y);
			float bedding=world.y*2.5+world.x*.17+world.z*.08+stone.r*.36+sin(world.z*2.1+world.x)*.15;
			float strata=smoothstep(.03,.21,abs(fract(bedding)-.5));
			float lichen=texture(lime,p.xz*.66+vec2(.15,.29)*world.y).g;
			float moss=smoothstep(.49,.82,stone.g*.72+lichen*.56+.27*n.y)*smoothstep(.12,.86,n.y);
			stone*=mix(.74,1.01,strata)*(.82+.37*lichen);
			base=(.42+base*.89)*stone*vec3(.77,.93,1.03);
			base=mix(base,base*vec3(.72,.943,.61)+vec3(.017,.021,.006),moss*.76);
			base*=mix(vec3(1.),vec3(.45,.74,.8),wet);
			rough=.92-.72*wet;
		}
	}else if(kind==14){
		vec3 grain=texture(slate,world.xz*.82).rgb;
		float edge=smoothstep(.63,1.18,abs(world.x+1.));
		if(world.z>0.) edge=smoothstep(.59,1.16,abs(world.z-4.45));
		base=COLOR.rgb*(.42+grain*1.08)*mix(vec3(1.04,1.04,1.),vec3(.61,.79,.54),edge);
		base*=.62+.38*n.y;
		glow=base*vec3(.19,.19,.16);
	}else if(kind==13){
		vec2 st=world.xz;
		vec3 slab=texture(paving,st*vec2(.4,.32)).rgb;
		vec3 stain=texture(slate,st*.58).rgb;
		float rim=1.-smoothstep(0.,.58,min(abs(st.x-3.14),abs(st.x-.7))+.4*stain.g-.22);
		float shade=(1.-smoothstep(.45,2.,abs(st.y)))*(1.-smoothstep(-1.8,-.5,world.y));
		base=slab*vec3(.97,1.02,1.05)*(.68+.68*stain.g);
		base*=mix(vec3(1.),vec3(.46,.69,.51),rim*.76);
		base*=mix(vec3(1.),vec3(.51,.7,.8),shade*.6);
		if(cavern){
			base=slab*vec3(.33,.49,.65)*(.52+.75*stain.g);
			base*=mix(.6,1.,1.-smoothstep(1.2,4.,abs(st.y)));
		}
		glow=base*vec3(.09,.14,.15);
		rough=.86;
	}else if(kind==4 || kind==5){
		base=kind==4?texture(door,UV).rgb:texture(lattice,UV).rgb;
		float paper=smoothstep(.35,.72,base.g);
		glow=base*vec3(1.,.76,.42)*(.22+.66*paper);
		base*=vec3(.85,.87,.84);
	}else if(kind==6){
		base=texture(cloud,UV).rgb;
		glow=.19*base;
		rough=.66;
	}else if(kind==8){
		base*=.68+texture(lime,world.xy*4.).g*.25;
		METALLIC=.44;
		rough=.44;
	}else if(kind==9){
		float rib=step(.84,fract(world.y*21.));
		base*=1.-.26*rib;
		float flame=.97+.033*sin(TIME*3.7+world.x*1.6)+.019*sin(TIME*7.8+world.z);
		glow=vec3(1.,.265,.042)*(.79-.23*rib)*flame;
	}else if(kind==10){
		float node=fract(world.y/.68);
		float streak=texture(timber,vec2(world.y*.48,2.6*(world.x+world.z))).r;
		base*=vec3(.59,.71,.75)*(.58+.34*node+.26*n.z+.39*streak);
		base*=mix(vec3(.52,.61,.72),vec3(1.),smoothstep(.01,2.37,world.y));
		rough=.64;
	}else{
		glow=base*.25;
	}
	if(kind==12 || kind==13 || kind==14){
		vec3 occlusion=ground_light(world);
		base*=occlusion;
		glow*=occlusion;
	}
	if(kind!=9 && kind!=11) base*=dapple(world);
	ALBEDO=base;
	ROUGHNESS=rough;
	SPECULAR=.28;
	EMISSION=glow;
}
