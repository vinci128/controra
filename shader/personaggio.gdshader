shader_type spatial;
// Burattini: pelle di legno dipinto con le venature, vesti di stoffa tessuta a mano, pietra dei marinai
// UV e UV2.x = posizione a riposo: la grana sta ferma sul corpo
uniform float pietra=0.0; uniform vec3 pelle:source_color=vec3(0.);
uniform vec3 occhi:source_color=vec3(1.);
uniform vec3 lampo=vec3(0.);
uniform float crepe=0.0; global uniform vec4 orlo_cielo; // luce del cielo sui contorni, un valore per luogo: stacca le figure dal fondo scuro
uniform float svanisci=0.0; uniform vec3 tinta=vec3(1.);
varying vec3 q; varying float al;
float h(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float no(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
void vertex(){q=vec3(UV,UV2.x);al=COLOR.a;}
#if CURRENT_RENDERER == RENDERER_MOBILE
// telefoni: pochissime letture, una sola faccia della grana
void fragment(){
	vec3 b=COLOR.rgb;float g=no(q*(pietra>.5?40.:80.));if(svanisci>0.&&no(q*14.)<svanisci)discard;
	ALBEDO=b*mix(1.,.62+.62*g,pietra>.5?1.:.45)*tinta;ROUGHNESS=mix(.82,.93,pietra);SPECULAR=.35;vec3 e=lampo;
	if(al<.5){ALBEDO=vec3(.02);e+=occhi*2.6;}
	if(pietra>.5&&crepe>0.)e+=occhi*crepe*smoothstep(.055,.0,abs(no(q*7.)-.5))*(1.2+.5*sin(TIME*3.));
	float fr=1.-clamp(dot(NORMAL,VIEW),0.,1.);fr*=fr*fr;EMISSION=e+orlo_cielo.rgb*orlo_cielo.a*fr*.7;
}
#else
void fragment(){
	float g=no(q*(pietra>.5?26.:60.))*.6+no(q*(pietra>.5?70.:140.))*.4;
	vec3 b=COLOR.rgb,c=b*mix(1.,.62+.62*g,pietra>.5?1.:.45);float ro=mix(.82,.93,pietra);
	if(svanisci>0.&&no(q*14.)<svanisci)discard;
	if(pietra<.5){
		vec3 d=abs(b/max(max(b.r,b.g),.001)-pelle/max(max(pelle.r,pelle.g),.001));float legno=1.-smoothstep(.03,.07,max(d.x,max(d.y,d.z)));legno*=step(.01,pelle.r);
		vec3 qa=abs(q.x)>.24&&q.y>1.2?q.yxz:q;float ve=no(vec3(qa.x*85.,qa.y*7.,qa.z*85.)),an=abs(fract(ve*3.5)-.5)*2.;
		vec3 cl=b*(.74+.4*an)*(.9+.2*g);cl=mix(cl,b*vec3(1.25,1.16,1.05),smoothstep(.62,.8,no(q*9.+4.))*.35); // la vernice consumata
		vec2 tr=q.y>1.2&&abs(q.x)>.24?q.yx:q.xy;vec2 fw=fwidth(tr*430.);float t=sin(tr.x*430.+q.z*430.)*sin(tr.y*430.)*(1.-clamp(max(fw.x,fw.y)*.7,0.,1.));
		c=mix(c*(1.+.2*t),cl,legno);ro=mix(.93,.48,legno);
	}
	// rilievo di trama, legno e pietra, preso dalla grana stessa
	float al2=dot(c,vec3(.35,.5,.15))/max(dot(b,vec3(.35,.5,.15)),.01);vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);float sx=dFdx(al2),sy=dFdy(al2);vec3 r1=cross(dy,NORMAL),r2=cross(NORMAL,dx);float dt=dot(dx,r1);
	float vic=1.-smoothstep(3.,12.,length(VERTEX));if(abs(dt)>1e-9)NORMAL=normalize(abs(dt)*NORMAL-sign(dt)*(sx*r1+sy*r2)*.006*vic);
	c*=tinta;ALBEDO=c;ROUGHNESS=ro;SPECULAR=.35;
	vec3 e=lampo;
	if(al<.5){ALBEDO=vec3(.02);e+=occhi*2.6;}
	if(pietra>.5){float k=abs(no(q*7.)-.5)+abs(no(q*17.+3.)-.5)*.35;e+=occhi*crepe*smoothstep(.055,.0,k)*(1.2+.5*sin(TIME*3.));}
	vec3 su=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;float fr=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.6);
	EMISSION=e+orlo_cielo.rgb*orlo_cielo.a*fr*(.45+.55*clamp(su.y*.8+.4,0.,1.));
	RIM=.25;RIM_TINT=.4;
}
#endif
