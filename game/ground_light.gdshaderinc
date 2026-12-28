uniform sampler2D terrace_contacts : repeat_disable, filter_linear;
uniform vec4 hero_foot=vec4(0.);

vec3 ground_light(vec3 world_pos){
	vec3 contacts=texture(terrace_contacts,(world_pos.xz+20.)/vec2(44.,32.)).rgb;
	float basin=1.-smoothstep(-1.66,-.54,world_pos.y);
	float high=smoothstep(.53,1.35,world_pos.y);
	float contact=dot(contacts,vec3(basin,1.-high-basin,high));

	// Project two nested penumbras onto the real receiving surfaces.
	// Reject other floors at the same XZ but allow adjacent stone risers.
	vec3 v=world_pos-hero_foot.xyz;
	vec2 local=v.xz/vec2(.61,.34);
	float radius2=dot(local,local);
	float shadow=.48*(1.-smoothstep(.025,1.,radius2));
	shadow+=.38*(1.-smoothstep(.01,.21,radius2));
	shadow*=hero_foot.w*(1.-smoothstep(.16,.4,abs(v.y)));
	return mix(vec3(1.),vec3(.4,.53,.59),contact)*mix(vec3(1.),vec3(.09,.13,.18),shadow);
}
