shader_type spatial;
render_mode cull_disabled;
// Muri, terra e rocce del mondo: colore per vertice, grana triplanare, colature, muschio e umidita'
uniform sampler2D grana:repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D rilievo:repeat_enable,filter_linear_mipmap_anisotropic,hint_normal;
uniform float muschio=.6; uniform float umido=0.; uniform float mare=-50.; uniform float tono=.92; uniform vec3 polvere:source_color=vec3(.45,.2,.12); uniform float quota_polvere=-50.;
// ogni luogo il suo muro: tinta; conci = quanta pietra si vede (1 tutta, meno = sotto l'intonaco che cade); secco = pietre senza malta
uniform vec3 tinta=vec3(1.); uniform float conci=0.; uniform vec2 misura=vec2(.62,.3); uniform float secco=0.; uniform float intonaco=9.; uniform vec3 pietra:source_color=vec3(.8,.72,.56);
float hh(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
varying vec3 w; varying vec3 nw;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;nw=normalize(mat3(MODEL_MATRIX)*NORMAL);}
#if CURRENT_RENDERER == RENDERER_MOBILE
// telefoni: pochissime letture, una sola faccia della grana
void fragment(){
	vec3 an=abs(nw);vec2 p=an.y>an.x&&an.y>an.z?w.xz:an.x>an.z?w.zy:w.xy;float g=texture(grana,p*.3).r,g2=texture(grana,p*1.6).r,G=texture(grana,w.xz*.021+w.y*.013).r;
	vec3 c=COLOR.rgb;float lum=dot(c,vec3(.3,.5,.2)),calce=smoothstep(.45,.75,lum);c*=tono*(.66+.44*g+.26*g2)*(.82+.36*G)*.92*tinta;
	if(conci>0.&&an.y<mix(.6,.86,step(.9,secco))&&lum>.05&&lum<intonaco){
		float r0=p.y/misura.y+(secco>0.?(g-.5)*secco*.55:0.),ri=floor(r0);if(an.x<=an.z)p.x=w.x;else p.x=w.z;float la=misura.x*(.75+.6*hh(vec2(ri,3.))),q0=p.x/la+hh(vec2(ri,7.))*5.,qi=floor(q0);
		vec2 bo=vec2(min(fract(q0),1.-fract(q0))*la,min(fract(r0),1.-fract(r0))*misura.y);float lon=clamp(-VERTEX.z*.03,0.,1.),fu=1.-smoothstep(.006,.022+.014*secco,min(bo.x,bo.y));
		float dove=conci>=1.?1.:smoothstep(1.-conci,1.-conci+.05,G*.75+g*.25+.12*(1.-smoothstep(0.,2.4,w.y-quota_polvere))*step(-40.,quota_polvere));
		vec3 cp=mix(c,pietra*tono*lum*1.5*(.62+.5*g+.3*g2),conci>=1.?.25:.8)*(.84+.32*hh(vec2(qi,ri)));cp*=1.-fu*.55*(1.-lon);c=mix(c,cp,dove);calce*=1.-dove;
	}
	float lato=1.-an.y,su=smoothstep(.45,.85,nw.y);
	c=mix(c,mix(vec3(.055,.06,.022),vec3(.10,.085,.03),g2),su*smoothstep(.52,.72,g*.6+G*.45)*muschio*(1.-calce*.6));
	c=mix(c,polvere*(.5+.5*g),smoothstep(quota_polvere+1.3+g,quota_polvere,w.y)*.4*lato);
	float U=max(1.-smoothstep(mare+.2,mare+1.1+g*.8,w.y),umido*smoothstep(.5,.72,G*.5+g*.55+su*.12));
	ALBEDO=c*mix(1.,.45,U);ROUGHNESS=mix(.94,.4,U);SPECULAR=.25;
}
#else
void fragment(){
	vec3 b=pow(abs(nw),vec3(4.));b/=b.x+b.y+b.z;vec3 p=w*.3;
	float g=texture(grana,p.zy).r*b.x+texture(grana,p.xz).r*b.y+texture(grana,p.xy).r*b.z;
	float g2=texture(grana,p.zy*5.3).r*b.x+texture(grana,p.xz*5.3).r*b.y+texture(grana,p.xy*5.3).r*b.z;
	float G=texture(grana,w.xz*.021+w.y*.013).r;
	vec3 c=COLOR.rgb;float lum=dot(c,vec3(.3,.5,.2));float calce=smoothstep(.45,.75,lum);
	vec3 nx=texture(rilievo,p.zy*2.6).xyz*2.-1.,ny=texture(rilievo,p.xz*2.6).xyz*2.-1.,nz=texture(rilievo,p.xy*2.6).xyz*2.-1.;
	vec3 nf=FRONT_FACING?nw:-nw;vec3 N=nf+(vec3(0.,nx.y,nx.x)*b.x+vec3(ny.x,0.,ny.y)*b.y+vec3(nz.x,nz.y,0.)*b.z)*mix(mix(.2,.42,abs(nw.y)),.13,calce);
	// da vicino: grana fitta, scabrosita' e capelli di crepa nell'intonaco; svaniscono con la distanza
	float vic=1.-smoothstep(9.,30.,length(VERTEX));float g3=.5;
	if(vic>0.){g3=texture(grana,p.zy*17.).r*b.x+texture(grana,p.xz*17.).r*b.y+texture(grana,p.xy*17.).r*b.z;
		vec3 fx=texture(rilievo,p.zy*11.).xyz*2.-1.,fy=texture(rilievo,p.xz*11.).xyz*2.-1.,fz=texture(rilievo,p.xy*11.).xyz*2.-1.;N+=(vec3(0.,fx.y,fx.x)*b.x+vec3(fy.x,0.,fy.y)*b.y+vec3(fz.x,fz.y,0.)*b.z)*vic*mix(.34,.2,calce);}
	c*=tono*(.66+.44*g+.26*g2)*(.82+.36*G)*mix(1.,.8+.4*g3,vic);
	c*=1.-.3*vic*calce*(1.-smoothstep(.0,.022,abs(g*.7+g2*.3-.52)))*smoothstep(.5,.62,G);
	c*=tinta;
	if(conci>0.&&abs(nw.y)<mix(.6,.86,step(.9,secco))&&lum>.05&&lum<intonaco){
		float u=abs(nw.x)>abs(nw.z)?w.z:w.x,r0=w.y/misura.y+(secco>0.?(g-.5)*secco*.55:0.),ri=floor(r0),la=misura.x*(.75+.6*hh(vec2(ri,3.))),q0=u/la+hh(vec2(ri,7.))*5.+(secco>0.?(g2-.5)*secco*.5:0.),qi=floor(q0);
		vec2 bo=vec2(min(fract(q0),1.-fract(q0))*la,min(fract(r0),1.-fract(r0))*misura.y);float lon=clamp(length(fwidth(w))*14.,0.,1.),fu=1.-smoothstep(.006,.022+.014*secco,min(bo.x,bo.y));
		float dove=conci>=1.?1.:smoothstep(1.-conci,1.-conci+.05,G*.75+g*.25+.12*(1.-smoothstep(0.,2.4,w.y-quota_polvere))*step(-40.,quota_polvere));
		vec3 cp=mix(c,pietra*tono*lum*1.5*(.62+.5*g+.3*g2),conci>=1.?.25:.8)*(.84+.32*hh(vec2(qi,ri)));cp*=1.-fu*.55*(1.-lon);c=mix(c,cp,dove);
		// lo spigolo smussato di ogni concio
		vec2 sm=vec2(fract(q0)<.5?-1.:1.,fract(r0)<.5?-1.:1.)*(1.-smoothstep(vec2(0.),vec2(.035+.03*secco),vec2(min(fract(q0),1.-fract(q0))*la,min(fract(r0),1.-fract(r0))*misura.y)));N+=(abs(nw.x)>abs(nw.z)?vec3(0.,sm.y,sm.x):vec3(sm.x,sm.y,0.))*.75*dove*(1.-lon);N+=(vec3(hh(vec2(qi,ri+9.)),hh(vec2(qi+5.,ri)),hh(vec2(qi,ri+3.)))-.5)*.16*dove*(1.-lon);calce*=1.-dove;
		float cad=dove*(1.-dove)*4.;c*=1.-cad*.35;
	}
	float lato=1.-abs(nw.y),su=smoothstep(.45,.85,nw.y);
	float col=smoothstep(.55,.75,texture(grana,vec2((w.x+w.z)*.23,w.y*.035)).r)*smoothstep(.35,.65,G);c*=1.-lato*col*mix(.16,.26,calce)*step(.05,muschio);
	c=mix(c,mix(vec3(.055,.06,.022),vec3(.10,.085,.03),g2),su*smoothstep(.52,.72,g*.6+G*.45)*muschio*(1.-calce*.6));
	float lo=smoothstep(quota_polvere+1.3+g,quota_polvere,w.y);c=mix(c,polvere*(.5+.5*g),lo*.4*lato);
	float on=.2*sin(TIME*.55+w.x*.12+w.z*.09),bag=1.-smoothstep(mare+.2+on,mare+1.1+on*.6+g*.8,w.y);
	float U=max(bag,umido*smoothstep(.5,.72,G*.5+g*.55+su*.12));c*=mix(1.,.45,U);
	ALBEDO=c;ROUGHNESS=mix(.94,.22,U);SPECULAR=mix(.25,.55,U);NORMAL=normalize((VIEW_MATRIX*vec4(normalize(N),0.)).xyz);
}
#endif
