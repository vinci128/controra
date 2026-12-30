shader_type spatial;
render_mode cull_disabled;
// Fronde: verde sopra, argento sotto, mosse dal vento
varying vec3 k;
void vertex(){vec3 p=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;float f=sin(TIME*1.5+p.x*.6+p.z*.4)+.5*sin(TIME*3.7+p.x*2.+p.y);VERTEX.x+=f*.05*(VERTEX.y+.2);k=COLOR.rgb;NORMAL=normalize(mix(NORMAL,vec3(0.,1.,0.),.55));}
void fragment(){ALBEDO=FRONT_FACING?k*.8:mix(k,vec3(.42,.45,.36),.55);ROUGHNESS=.7;SPECULAR=.25;BACKLIGHT=k*.9;}
