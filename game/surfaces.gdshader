shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
uniform sampler2D timber : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D tile : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D lime : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D slate : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D door : source_color, repeat_disable, filter_nearest_mipmap;
uniform sampler2D lattice : source_color, repeat_disable, filter_nearest_mipmap;
uniform sampler2D cloud : source_color, repeat_enable, filter_nearest_mipmap;
uniform sampler2D masonry : source_color, repeat_enable, filter_nearest_mipmap;
varying vec3 world;
varying vec3 n;
varying flat int kind;
void vertex(){
	world=VERTEX;
	n=abs(NORMAL);
	kind=int(UV2.x+.5);
}
void fragment(){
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
		}else{
			// Triplanar projection keeps strata continuous across the rounded sides.
			vec3 w=n*n;
			w/=max(.001,w.x+w.y+w.z);
			vec3 p=world*1.02;
			vec3 stone=texture(slate,p.zy).rgb*w.x+texture(slate,p.xz).rgb*w.y+texture(slate,p.xy).rgb*w.z;
			float bank=abs(world.x-3.-.58*sin(world.z*.63));
			float wet=(1.-smoothstep(-.34,-.04,world.y))*(1.-smoothstep(1.95,2.55,bank));
			float moss=smoothstep(.28,.65,stone.g+.15*n.y-.3*world.y)*smoothstep(.14,.94,n.y);
			base=(.42+base*.89)*stone*vec3(.77,.93,1.03);
			base=mix(base,base*vec3(.69,1.02,.49),moss*.82);
			base*=mix(vec3(1.),vec3(.45,.74,.8),wet);
			rough=.92-.72*wet;
		}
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
		glow=vec3(1.,.24,.034)*(.71-.23*rib);
	}else if(kind==10){
		float node=fract(world.y/.68);
		float streak=texture(timber,vec2(world.y*.48,2.6*(world.x+world.z))).r;
		base*=vec3(.59,.71,.75)*(.58+.34*node+.26*n.z+.39*streak);
		base*=mix(vec3(.52,.61,.72),vec3(1.),smoothstep(.01,2.37,world.y));
		rough=.64;
	}else{
		glow=base*.25;
	}
	ALBEDO=base;
	ROUGHNESS=rough;
	SPECULAR=.28;
	EMISSION=glow;
}