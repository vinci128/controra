shader_type spatial;
render_mode diffuse_lambert,specular_disabled,cull_disabled;
// Le cose di chi dorme: sedie e imposte sospese, che respirano piano. INSTANCE_CUSTOM.x: fase
void vertex(){
	float f=INSTANCE_CUSTOM.x*6.283,t=TIME*.35+f;float a=sin(t*.7)*.22,b=TIME*.05*(INSTANCE_CUSTOM.y-.5)+f;
	mat3 rx=mat3(vec3(1.,0.,0.),vec3(0.,cos(a),sin(a)),vec3(0.,-sin(a),cos(a))),ry=mat3(vec3(cos(b),0.,-sin(b)),vec3(0.,1.,0.),vec3(sin(b),0.,cos(b)));
	VERTEX=ry*rx*VERTEX+vec3(0.,sin(t)*.7,0.);NORMAL=ry*rx*NORMAL;
}
void fragment(){ALBEDO=COLOR.rgb;ROUGHNESS=.95;EMISSION=COLOR.rgb*.10;}
