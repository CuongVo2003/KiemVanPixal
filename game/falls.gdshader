shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_opaque;
varying vec3 p;
float hash(float x){ return fract(sin(x*72.27)*783.86); }
void vertex(){ p=VERTEX; }
void fragment(){
	float y=floor(p.y*68.)/68.;
	float x=p.x+.047*sin(2.1*y+TIME)+.019*sin(6.*y+TIME*3.);
	float lane=floor(x*48.);
	float grain=hash(lane);
	float head=4.12-y;
	float t=TIME*(1.28+.53*grain);
	float band=sin(x*17.+y*.27)+.34*sin(x*44.-head*.87);
	float run=fract(y*.53+t+hash(floor(lane*.34)));
	float streak=smoothstep(.54,1.,run)*step(.17,grain);
	float width=1.-smoothstep(.56,.95,abs(x-4.34)+.1*grain);
	float spray=1.-smoothstep(-2.35,-.94,y-grain*.47);
	float light=clamp(.52+band*.22+streak*.32+.15*grain+spray*.6,0.,1.);
	ALBEDO=mix(vec3(.074,.28,.32),vec3(.91,1.,.95),light);
	ALPHA=width*smoothstep(-.08,.34,head+grain*.2)*clamp(.54+band*.17+streak*.33+spray,.0,1.);
}
