shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float distance_run;
uniform float progress;
void fragment(){
	vec2 p=(UV-.5)*vec2(distance_run+2.8,2.8);
	float d=length(vec2(max(0.,abs(p.x)-distance_run*.5),p.y));
	float border=smoothstep(1.205,1.25,d);
	float wave=1.-smoothstep(.015,.045,abs(d-1.28*progress));
	float arrow=1.-smoothstep(.01,.065,abs(fract(p.x+abs(p.y)*.74-progress*2.)-.5));
	arrow*=1.-smoothstep(.18,.31,abs(p.y));
	float light=max(border,max(wave*.54,arrow));
	ALBEDO=mix(vec3(.94,.055,.028),vec3(1.,.78,.37),light*.87);
	ALPHA=(.23+.27*progress+.56*light)*(1.-smoothstep(1.255,1.28,d));
}