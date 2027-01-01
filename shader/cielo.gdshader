shader_type sky;
// Il cielo del sonno: il sole nero e' la pupilla di un occhio socchiuso, la corona respira, si vedono le stelle a mezzogiorno. giorno=1: la campana ha suonato le due
// basso, medio e alto sono i colori del cielo; ogni luogo ha i suoi (dati/gioco.json, "luci")
uniform float giorno=0.0; uniform vec3 sole=vec3(-.2,.27,1.); uniform vec3 basso=vec3(.62,.15,.05); uniform vec3 medio=vec3(.20,.05,.09); uniform vec3 alto=vec3(.022,.012,.045); uniform float nubi=.72; uniform vec3 orlo_nubi=vec3(.75,.24,.13); uniform float fuoco_sole=1.; uniform float verso_sole=.7;
#if CURRENT_RENDERER == RENDERER_MOBILE
#define ORA 20.
#define GIRI 3
#define ORLO n(q*1.3+normalize(e.xz-v.xz*.5+.001)*.12)*.5+.22
#else
#define ORA TIME
#define GIRI 5
#define ORLO fbm(q*1.3+normalize(e.xz-v.xz*.5+.001)*.12+ORA*.008)
#endif
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float a=.5,s=0.;for(int i=0;i<GIRI;i++){s+=a*n(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return s;}
void sky(){
	vec3 v=normalize(EYEDIR),e=normalize(sole);float y=max(v.y,0.);
	vec3 s=mix(basso,medio,smoothstep(0.,.17,y));s=mix(s,alto,smoothstep(.1,.55,y));float az=atan(v.x,v.z);s*=.9+.2*n(vec2(az*5.+y*2.,y*70.));
	float verso=max(dot(normalize(vec3(v.x,0.,v.z)),normalize(vec3(e.x,0.,e.z))),0.);s*=1.1-verso_sole+verso_sole*verso*verso;
	vec3 rx=normalize(cross(vec3(0,1,0),e)),uy=cross(e,rx);vec2 p=vec2(dot(v,rx),dot(v,uy));float r=length(p),a=atan(p.y,p.x),f=step(0.,dot(v,e));
	vec2 q=v.xz/(y+.16)*.9;float c=fbm(q*1.3+ORA*.008),c2=ORLO;
	float vela=smoothstep(.015,.14,y),st=(c-.42)/.1,fo=clamp(floor(st)+smoothstep(.0,.07,fract(st)),0.,3.)/3.,filo_n=step(0.,st)*step(st,3.)*(1.-smoothstep(.03,.16,fract(st)));float nub=mix(smoothstep(.42,.72,c),fo,.6)*vela;float orlo=clamp((c-c2)*5.+.35,0.,1.);
	vec3 cn=mix(medio*.17,orlo_nubi,clamp(orlo+filo_n*.22,0.,1.)*(.35+.65*exp(-r*1.6)*f));s=mix(s,cn,nub*nubi);
	float raggi=.55+.45*n(vec2(a*3.2+ORA*.03,2.))+.3*n(vec2(a*11.,ORA*.05));
	float cor=f*exp(-max(r-.085,0.)*(17./raggi));
	s+=(vec3(1.6,1.15,.85)*cor*1.1+f*mix(vec3(.5,.13,.05),basso,.5)*exp(-r*4.2)*.5)*fuoco_sole;
	float re=.5+.5*sin(ORA*.85),dita=pow(n(vec2(a*2.2+ORA*.02,4.)),2.)*.8+pow(n(vec2(a*6.5-ORA*.03,9.)),3.)*.7;
	s+=f*mix(vec3(1.3,.95,.75),basso*1.6,.35)*dita*exp(-max(r-.085,0.)*mix(8.5,6.5,re))*.55*fuoco_sole*(1.-nub*.5);
	for(int i=0;i<3;i++){float k=float(i),ap=(.150+.052*k)*mix(.90,1.04,re),la=.40+.10*k,yy=ap*(1.-p.x*p.x/(la*la));s+=f*step(abs(p.x),la)*mix(vec3(1.,.62,.32),orlo_nubi,.4)*exp(-pow((abs(p.y)-yy)/(.0035+.006*k),2.))*(.34-.10*k)*smoothstep(la,la*.55,abs(p.x));}
	vec2 g2=vec2(az*34.,asin(clamp(v.y,-1.,1.))*34.),ig=floor(g2);float hs=h(ig+7.);vec2 ce=fract(g2)-.5-vec2(h(ig+3.)-.5,h(ig+11.)-.5)*.6;
	s+=vec3(.85,.88,1.)*step(.90,hs)*smoothstep(.085,.0,length(ce*vec2(max(.25,1.-y),1.)))*(.55+.45*sin(ORA*1.3+hs*200.))*smoothstep(.12,.4,y)*(1.-nub)*.9;
	s=mix(s,vec3(.004,.002,.008),f*(1.-smoothstep(.082,.0865,r)));
	s+=f*vec3(3.,1.5,.9)*smoothstep(.0055,0.,abs(r-.087))*.8;
	vec3 g=mix(vec3(.55,.74,.9),vec3(.06,.24,.6),smoothstep(0.,.55,y));g=mix(g,vec3(.95),nub*.4);g+=f*vec3(1.,.93,.8)*(exp(-r*7.)*.8+6.*(1.-smoothstep(.05,.056,r)));
	COLOR=mix(s,g,giorno);
	if(v.y<0.)COLOR=mix(COLOR,mix(vec3(.05,.022,.035),vec3(.2,.34,.42),giorno),smoothstep(0.,-.12,v.y));
}
