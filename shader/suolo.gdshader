shader_type spatial;
// Pavimenti piani: terra rossa, chianche, mosaico. La texture fa anche da rilievo
uniform sampler2D disegno:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D grana:repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec2 passo=vec2(.19); uniform float rilievo=1.; uniform float lucido=0.; uniform float acceso=0.; uniform bool uv_mesh=false; uniform float tono=1.; uniform float tondo=0.; uniform float satura=1.; uniform vec3 tinta=vec3(1.);
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
#if CURRENT_RENDERER == RENDERER_MOBILE
// telefoni: pochissime letture, una sola faccia della grana
void fragment(){
	vec2 u=uv_mesh?UV:w.xz*passo;vec3 t=texture(disegno,u).rgb;float g=texture(grana,w.xz*.05).r,g2=texture(grana,w.xz*.9).r;
	vec3 c=t*tono*(.7+.35*g+.3*g2);c=mix(vec3(dot(c,vec3(.35,.5,.15))),c,satura)*tinta;
	ALBEDO=c;ROUGHNESS=mix(.95,.5,lucido*smoothstep(.45,.7,g));SPECULAR=.3;EMISSION=c*acceso;if(tondo>0.&&length(UV-.5)>.5)discard;
}
#else
void fragment(){
	vec2 u=uv_mesh?UV:w.xz*passo;vec2 e=vec2(1./512.);vec3 k=vec3(.33);
	float h=dot(texture(disegno,u).rgb,k),hx=dot(texture(disegno,u+vec2(e.x*1.5,0.)).rgb,k),hz=dot(texture(disegno,u+vec2(0.,e.y*1.5)).rgb,k);
	float g=texture(grana,w.xz*.05).r,g2=texture(grana,w.xz*.9).r,G=texture(grana,w.xz*.013).r;
	vec3 c=texture(disegno,u).rgb*tono*(.7+.35*g+.3*g2)*(.8+.4*G);
	c=mix(vec3(dot(c,vec3(.35,.5,.15))),c,satura)*tinta;
	vec3 N=normalize(vec3((h-hx)*rilievo,.35,(h-hz)*rilievo));
	float vic=1.-smoothstep(7.,24.,length(VERTEX)); // da vicino: la pietra consumata, la terra sgranata
	if(vic>0.){float a=texture(grana,w.xz*3.1).r,ax=texture(grana,w.xz*3.1+vec2(.004,0.)).r,az=texture(grana,w.xz*3.1+vec2(0.,.004)).r;N=normalize(N+vec3(a-ax,0.,a-az)*2.2*vic);c*=mix(1.,.8+.4*a,vic);}
	float U=lucido*smoothstep(.45,.7,g*.7+g2*.3)*smoothstep(.12,.3,h);
	ALBEDO=c;ROUGHNESS=mix(.95,.3,U);SPECULAR=mix(.25,.5,U);EMISSION=c*acceso;NORMAL=normalize((VIEW_MATRIX*vec4(N,0.)).xyz);
	if(tondo>0.&&length(UV-.5)>.5)discard;
}
#endif
