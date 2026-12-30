shader_type spatial;
render_mode cull_disabled;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;float h=clamp((5.-w.y)*.6,0.,1.);VERTEX.z+=h*(sin(TIME*2.1+w.x*1.7+w.y*2.)*.16+.08*sin(TIME*3.7+w.x*3.));}
void fragment(){ALBEDO=COLOR.rgb*.9;ROUGHNESS=.95;BACKLIGHT=COLOR.rgb*.5;}
