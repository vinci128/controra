shader_type spatial;
render_mode cull_disabled;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;float h=clamp((5.-w.y)*.6,0.,1.);VERTEX.z+=h*(sin(TIME*2.1+w.x*1.7+w.y*2.)*.16+.08*sin(TIME*3.7+w.x*3.));}
void fragment(){vec2 t=vec2(w.x+w.z,w.y)*210.;float f=clamp(1.-max(fwidth(t.x),fwidth(t.y))*.6,0.,1.);float tr=sin(t.x)*sin(t.y)*f,pi=sin((w.x+w.z)*9.+sin(w.y*2.3)*1.4);ALBEDO=COLOR.rgb*.9*(1.+.16*tr)*(.92+.1*pi);ROUGHNESS=.95;BACKLIGHT=COLOR.rgb*.5;}
