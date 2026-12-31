shader_type spatial;
render_mode cull_disabled;
uniform vec3 tinta=vec3(1.); varying float alto;
void vertex(){alto=COLOR.a;vec3 p=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;float f=sin(TIME*1.7+p.x*.5+p.z*.35)+.5*sin(TIME*4.1+p.x*1.9);VERTEX.xz+=vec2(.13,-.09)*f*alto*alto;}
void fragment(){ALBEDO=COLOR.rgb*tinta*(.5+.5*alto);ROUGHNESS=.9;SPECULAR=.1;BACKLIGHT=COLOR.rgb*tinta*.5*alto;NORMAL=normalize(mix(NORMAL,(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz,.6));}
