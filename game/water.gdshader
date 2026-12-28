shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 p;
uniform sampler2D stones: source_color,repeat_enable,filter_nearest_mipmap;
void vertex(){p=VERTEX;}
void fragment(){
	vec2 q=floor(p.xz*58.)/58.;
	float t=TIME;
	float z=q.y-t*.53;
	float x=q.x+sin(z*6.)*.051;
	float w=sin(17.*z+sin(x*5.+z*7.)*1.6)+.6*sin(39.*z+sin(x*9.)*2.3)+.36*sin(x*22.-t*4.+z*53.);
	float d=abs(q.x-4.02-.14*sin(q.y*1.6));
	float bank=smoothstep(.06,1.05,d+w*.055);
	vec3 bed=texture(stones,q*.48+w*.024).rgb;
	vec3 water=mix(vec3(.065,.265,.313),vec3(.21,.57,.52),bank);
	water+=bed*vec3(.08,.16,.21)*bank;
	float awning=1.-smoothstep(.9,1.85,abs(q.y+.43)-.13*w);
	float flecks=step(1.32,w)*(.34+.18*sin(q.x*13.));
	float edge=smoothstep(.75,1.12,d+.075*w)*(1.-smoothstep(1.17,1.48,d))*.76;
	float reflected=sin(q.x*6.1+q.y*.59+sin(q.y*8.)*.21+.36*w);
	water=mix(water,vec3(.97,.78,.51),.24*smoothstep(.3,1.,reflected)*smoothstep(-2.,3.,-q.y));
	water+=vec3(.71,.89,.82)*(flecks+edge*.36);
	water*=1.-awning*.58;
	water+=vec3(.93,.49,.17)*pow(max(0.,reflected),8.)*bank*.35*exp(-abs(q.y+2.));
	float pool=length((q-vec2(4.34,-13.51))*vec2(.72,1.));
	float foam=1.-smoothstep(.38,1.72,pool+w*.13);
	water=mix(water,vec3(.73,.96,.92),foam*(.73+.21*sin(18.*pool-7.*t)));
	water+=vec3(.18,.32,.3)*exp(-pool*.63)*smoothstep(.67,1.,sin(pool*16.-t*5.+w));
	ALBEDO=water;
}
