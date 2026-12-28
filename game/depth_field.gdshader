shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D scene_color : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec2 sharp_depth=vec2(25.0,30.0);
uniform float spread=1.;
uniform vec3 sun_axis=vec3(-.68,.59,.43);

void vertex(){
	POSITION=vec4(VERTEX.xy,1.,1.);
}

void fragment(){
	vec2 uv=SCREEN_UV;
	float depth=textureLod(scene_depth,uv,0.).r;
	// The Compatibility renderer maps window depth to OpenGL clip space.
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		vec3 ndc=vec3(uv,depth)*2.-1.;
	#else
		vec3 ndc=vec3(uv*2.-1.,depth);
	#endif
	vec4 view=INV_PROJECTION_MATRIX*vec4(ndc,1.);
	vec3 eye=view.xyz/max(view.w,.00001);
	float distance_z=-eye.z;
	float beyond=max(0.,distance_z-sharp_depth.y);
	float in_front=max(0.,sharp_depth.x-distance_z);
	float near_blur=smoothstep(.68,5.8,in_front);
	float far_blur=smoothstep(1.,9.8,beyond);
	float geometry=step(.000001,depth);
	float falloff=max(near_blur,far_blur)*geometry;
	vec3 color=textureLod(scene_color,uv,0.).rgb;
	// A short six-tap iris only on defocused geometry. No samples on the
	// playing plane, the sky painting, or transparent character layers.
	if(falloff>.012){
		vec2 radius=(3.65*near_blur+1.85*far_blur)*spread/VIEWPORT_SIZE;
		vec2 a=radius*vec2(1.,0.);
		vec2 b=radius*vec2(.5,.866);
		vec2 c=radius*vec2(-.5,.866);
		vec3 field=textureLod(scene_color,uv+a,0.).rgb+textureLod(scene_color,uv-a,0.).rgb;
		field+=textureLod(scene_color,uv+b,0.).rgb+textureLod(scene_color,uv-b,0.).rgb;
		field+=textureLod(scene_color,uv+c,0.).rgb+textureLod(scene_color,uv-c,0.).rgb;
		color=mix(color,field/6.,.82*falloff);
	}
	if(geometry>.5){
		vec3 world=(INV_VIEW_MATRIX*vec4(eye,1.)).xyz;
		// Thin jade mist follows the channel and gathers at the waterfall.
		float channel=1.-smoothstep(.8,3.9,abs(world.x-4.2));
		float low=1.-smoothstep(-2.5,1.2,world.y);
		float spray=1.-smoothstep(1.,5.1,length(world.xz-vec2(4.34,-13.5)));
		float veil=(.08*channel*low+.10*spray)*(.58+.42*far_blur);
		color=mix(color,vec3(.61,.82,.79),veil);
		// Light volume at a fixed height between the lens and the backdrop.
		vec3 origin=INV_VIEW_MATRIX[3].xyz;
		vec3 sample_pos=mix(origin,world,min(1.,sharp_depth.y/distance_z));
		vec2 shaft=sample_pos.xz-sun_axis.xz*sample_pos.y/max(.15,sun_axis.y);
		float s=shaft.x*.78+shaft.y*.46;
		float strips=.5+.5*sin(3.28*s+.54*sin(5.9*s+TIME*.15)+TIME*.09);
		float shafts=strips*strips*strips*(.66+.34*sin(s*12.4-TIME*.18));
		float gap=smoothstep(.25,6.6,beyond);
		color+=vec3(1.,.76,.4)*(.012+.081*shafts)*gap;
		color*=mix(vec3(1.),vec3(.77,.845,.89),near_blur);
	}
	ALBEDO=color;
	ALPHA=1.;
}
