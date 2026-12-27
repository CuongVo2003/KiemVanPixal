shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture,repeat_disable,filter_linear_mipmap;
void fragment(){
	vec2 p=UV-vec2(.5,.47);
	float edge=smoothstep(.105,.54,dot(p,p));
	float sun=pow(max(0.,1.-length((UV-vec2(.19,-.04))*vec2(1.28,1.))),2.4);
	float ray=UV.x-UV.y*.42;
	float shaft=pow(.5+.5*sin(ray*49.+sin(ray*14.)+TIME*.24),4.)+.48*pow(.5+.5*sin(ray*137.-TIME*.29),7.);
	float blur=3.6*smoothstep(.737,1.022,UV.y)+1.65*(1.-smoothstep(.0,.195,UV.y));
	vec3 col=textureLod(scene,SCREEN_UV,blur).rgb;
	vec3 light=textureLod(scene,SCREEN_UV,4.3).rgb;
	float l=dot(col,vec3(.299,.587,.114));
	col=mix(vec3(l),col,.94);
	// Indigo in the shade and straw in the highlights. Preserve ink outlines.
	col=col*1.09-.048;
	col+=vec3(-.018,.007,.041)*(1.-smoothstep(.06,.66,l));
	col+=vec3(.038,.012,-.024)*smoothstep(.33,.93,l);
	col+=max(light-.58,vec3(0.))*.36;
	col+=vec3(1.,.81,.51)*sun*(.095+.175*shaft);
	col-=.36*max(col-.82,vec3(0.));
	col=mix(col,vec3(.024,.084,.113),edge*.48);
	col*=1.-.29*smoothstep(.74,1.,UV.y);
	COLOR=vec4(col,1.);
}