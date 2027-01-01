shader_type canvas_item;
// Il sogno dentro il sogno: il mondo e' allo specchio, i colori si stingono e i bordi respirano. bordo: quanto ci si sta svegliando
uniform sampler2D schermo:hint_screen_texture,repeat_disable,filter_linear;uniform float bordo=0.;uniform float ora=0.;
void fragment(){
	vec2 u=vec2(1.-SCREEN_UV.x,SCREEN_UV.y),c=u-.5;float r=dot(c,c)*2.;
	u+=vec2(sin(u.y*9.+ora*.9),cos(u.x*8.+ora*.7))*.0035*smoothstep(.1,.5,r);
	float s=.0022*r;vec3 t=vec3(texture(schermo,u+c*s).r,texture(schermo,u).g,texture(schermo,u-c*s).b);
	float v=smoothstep(.62-.5*bordo,1.05-.55*bordo,r+.03*sin(ora*.85));COLOR=vec4(mix(t,vec3(.86,.89,.95),v*(.5+.5*bordo)),1.);
}
