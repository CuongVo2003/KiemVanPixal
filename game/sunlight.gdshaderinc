// The same patch of light falls on sleeves, foliage, roofs and paths.
// Project along the key light onto the village plane, independent of camera.
float sun_hash(vec2 v){
	vec3 i=fract(v.xyx*vec3(.1031,.103,.0973));
	i+=dot(i,i.yzx+33.33);
	return fract((i.x+i.y)*i.z);
}
float sun_noise(vec2 v){
	vec2 a=floor(v),b=fract(v);
	b=b*b*(3.-2.*b);
	return mix(mix(sun_hash(a),sun_hash(a+vec2(1.,0.)),b.x),
		mix(sun_hash(a+vec2(0.,1.)),sun_hash(a+vec2(1.,1.)),b.x),b.y);
}
float filtered_sun(vec3 at){
	vec2 p=at.xz-vec2(-1.167,.73)*at.y;
	p=floor(p*40.)/40.+vec2(.036,.012)*TIME;
	float crown=sun_noise(p*.54);
	float openings=sun_noise(p*2.13+vec2(6.,-9.));
	float shelter=1.-smoothstep(.45,1.92,abs(at.z));
	shelter*=1.-smoothstep(-1.35,-.2,at.y);
	float leaves=smoothstep(.29,.695,crown*.73+openings*.27);
	return mix(.18+.82*leaves,0.,shelter);
}
vec3 dapple(vec3 at){
	float light=filtered_sun(at);
	return mix(vec3(.745,.887,.948),vec3(1.079,1.042,.973),light);
}
