shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform vec3 colore:source_color=vec3(1.,.8,.5); uniform float forza=.2;
void fragment(){float b=pow(abs(dot(normalize(NORMAL),normalize(VIEW))),1.6);ALBEDO=colore*forza*b*smoothstep(0.,.5,UV.y)*smoothstep(1.,.6,UV.y);}
