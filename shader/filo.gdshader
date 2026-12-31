shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,shadows_disabled;
// I fili dei pupi: un nastro che guarda sempre la camera e svanisce verso l'alto. INSTANCE_CUSTOM: colore e forza
varying vec4 k; varying float y;
void vertex(){
	vec3 a=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz,b=(MODEL_MATRIX*vec4(0.,1.,0.,1.)).xyz,p=mix(a,b,VERTEX.y),v=p-CAMERA_POSITION_WORLD;
	vec3 l=normalize(cross(b-a,v));y=VERTEX.y;k=INSTANCE_CUSTOM;p+=l*VERTEX.x*max(.0055,length(v)*.0013);POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){ALBEDO=k.rgb;ALPHA=k.a*pow(clamp(1.-y,0.,1.),1.4);}
