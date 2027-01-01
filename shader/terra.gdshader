shader_type spatial;
// Roccia e sabbia: colore per vertice, grana triplanare, bagnato vicino al mare
uniform sampler2D grana:repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D rilievo:repeat_enable,filter_linear_mipmap_anisotropic,hint_normal;
uniform float scala=.35; uniform float forza=.8; uniform float sabbia=0.; uniform float mare=.0; uniform vec3 tinta=vec3(1.);
uniform vec3 orme[24]; uniform int n_orme=0;
varying vec3 w; varying vec3 nw;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;nw=normalize(mat3(MODEL_MATRIX)*NORMAL);}
#if CURRENT_RENDERER == RENDERER_MOBILE
// telefoni: pochissime letture, una sola faccia della grana
void fragment(){
	vec3 an=abs(nw);vec2 p=an.y>an.x&&an.y>an.z?w.xz:an.x>an.z?w.zy:w.xy;float g=texture(grana,p*scala).r,g2=texture(grana,p*scala*5.).r;
	vec3 c=COLOR.rgb*tinta*(.62+.5*g+.26*g2);
	if(sabbia>.5)c*=.93+.1*(sin(w.x*3.1+w.z*7.4+g*7.)*.5+.5);else c=mix(c*.98,vec3(.10,.115,.05),smoothstep(.62,.8,g)*smoothstep(.55,.9,nw.y)*.7);
	float bag=1.-smoothstep(mare+.12,mare+.75,w.y);ALBEDO=c*mix(1.,.42,bag);ROUGHNESS=mix(.93,.3,bag);SPECULAR=.3;
}
#else
void fragment(){
	vec3 b=pow(abs(nw),vec3(4.));b/=b.x+b.y+b.z;vec3 p=w*scala;
	float g=texture(grana,p.zy).r*b.x+texture(grana,p.xz).r*b.y+texture(grana,p.xy).r*b.z;
	float g2=texture(grana,p.zy*5.).r*b.x+texture(grana,p.xz*5.).r*b.y+texture(grana,p.xy*5.).r*b.z;
	vec3 nx=texture(rilievo,p.zy*2.).xyz*2.-1.,ny=texture(rilievo,p.xz*2.).xyz*2.-1.,nz=texture(rilievo,p.xy*2.).xyz*2.-1.;
	vec3 N=nw+(vec3(0.,nx.y,nx.x)*b.x+vec3(ny.x,0.,ny.y)*b.y+vec3(nz.x,nz.y,0.)*b.z)*forza*.55;
	vec3 c=COLOR.rgb*tinta*(.62+.5*g+.26*g2);float r=.93;
	float vic=1.-smoothstep(9.,32.,length(VERTEX)); // da vicino: scaglie, buchi e fessure
	if(vic>0.){vec3 q=w*1.9;float g3=texture(grana,q.zy).r*b.x+texture(grana,q.xz).r*b.y+texture(grana,q.xy).r*b.z;vec3 fx=texture(rilievo,q.zy*1.7).xyz*2.-1.,fy=texture(rilievo,q.xz*1.7).xyz*2.-1.,fz=texture(rilievo,q.xy*1.7).xyz*2.-1.;
		N+=(vec3(0.,fx.y,fx.x)*b.x+vec3(fy.x,0.,fy.y)*b.y+vec3(fz.x,fz.y,0.)*b.z)*vic*forza*.42;c*=mix(1.,.76+.48*g3,vic);c*=1.-.35*vic*(1.-sabbia)*(1.-smoothstep(0.,.02,abs(g2*.6+g*.4-.5)));}
	if(sabbia>.5){float o=sin(w.x*3.1+w.z*7.4+g*7.)*.5+.5;c*=.93+.1*o;N+=vec3(.35,0.,.8)*(o-.5)*.16;}
	else{float st=smoothstep(.35,.65,texture(grana,vec2(w.y*.16+g*.05,.3)).r);c*=mix(.8,1.07,st);c=mix(c,vec3(.10,.115,.05),smoothstep(.62,.8,g)*smoothstep(.55,.9,nw.y)*.7);}
	float on=.22*sin(TIME*.55+w.x*.12+w.z*.09),bag=1.-smoothstep(mare+.12+on,mare+.75+on*.6,w.y);
	c*=mix(1.,.42,bag);r=mix(r,.16,bag*.9);
	ALBEDO=c;ROUGHNESS=r;SPECULAR=mix(.3,.6,bag);NORMAL=normalize((VIEW_MATRIX*vec4(normalize(N),0.)).xyz);
}
#endif
