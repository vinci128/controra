shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform float acceso=1.;
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z)),0.),vec4(0.,1.,0.,0.),vec4(normalize(vec3(INV_VIEW_MATRIX[2].x,0.,INV_VIEW_MATRIX[2].z)),0.),MODEL_MATRIX[3]);}
void fragment(){vec2 u=vec2(UV.x*2.-1.,1.-UV.y);float t=TIME*1.7;u.x+=(n(vec2(u.x*2.,u.y*3.-t*1.6))-.5)*.75*u.y;
	float f=n(vec2(u.x*3.,u.y*2.6-t*1.9))*.6+n(vec2(u.x*7.,u.y*5.-t*3.))*.4;float s=(1.-u.y)*1.15-abs(u.x)*(1.5+u.y*1.6)+(f-.5)*.9*u.y+.02;
	s=floor(clamp(s,0.,1.)*5.)/5.;s*=smoothstep(0.,.06,u.y+.03);
	ALBEDO=mix(vec3(1.3,.16,.02),vec3(3.2,1.8,.6),smoothstep(.15,.8,s))*step(.15,s)*acceso;}
