shader_type spatial;
render_mode cull_disabled,shadows_disabled;
uniform float forza=2.6;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){ALBEDO=COLOR.rgb*.2;EMISSION=COLOR.rgb*forza*(.93+.07*sin(TIME*9.+w.x*4.+w.z*3.)*sin(TIME*5.3+w.z*7.));ROUGHNESS=1.;}
