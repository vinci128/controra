shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,blend_add,fog_disabled;
uniform vec3 colore=vec3(1.2,.45,.14); uniform float forza=1.; uniform float disco=0.; uniform float u=0.;
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
varying vec3 l; void vertex(){l=VERTEX;}
void fragment(){float a;
	if(disco>.5){float r=length(l.xz);a=smoothstep(.06,.0,abs(r-.94))*1.1+smoothstep(1.,.3,r)*.12+step(r,u)*step(r,1.)*(.22+.3*n(l.xz*9.+TIME));}
	else{float k=1.-UV.y;a=(1.-k)*(1.-k)*(.35+.9*n(vec2(atan(l.x,l.z)*9.,k*3.-TIME*3.)));}
	ALBEDO=colore*a*forza;}
