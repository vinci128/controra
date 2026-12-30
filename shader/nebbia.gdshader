shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform float forza=1.;
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void fragment(){vec2 u=UV;float a=n(u*vec2(5.,4.)+vec2(TIME*.12,TIME*.35))*.55+n(u*vec2(12.,9.)+vec2(-TIME*.2,TIME*.6))*.45;
	ALBEDO=mix(vec3(.34,.22,.24),vec3(.8,.66,.62),a);ALPHA=forza*smoothstep(1.5,7.,-VERTEX.z)*(.25+.75*a)*smoothstep(0.,.55,u.y)*smoothstep(0.,.22,u.x)*smoothstep(1.,.78,u.x);}
