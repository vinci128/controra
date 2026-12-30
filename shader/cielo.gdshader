shader_type sky;
// Il sole nero della controra. giorno=1: la campana ha suonato le due
uniform float giorno=0.0; uniform vec3 sole=vec3(-.2,.27,1.);
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*n(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return s;}
void sky(){
	vec3 v=normalize(EYEDIR),e=normalize(sole);float y=max(v.y,0.);
	vec3 s=mix(vec3(.62,.15,.05),vec3(.20,.05,.09),smoothstep(0.,.17,y));s=mix(s,vec3(.022,.012,.045),smoothstep(.1,.55,y));
	float verso=max(dot(normalize(vec3(v.x,0.,v.z)),normalize(vec3(e.x,0.,e.z))),0.);s*=.4+.7*verso*verso;
	vec3 rx=normalize(cross(vec3(0,1,0),e)),uy=cross(e,rx);vec2 p=vec2(dot(v,rx),dot(v,uy));float r=length(p),a=atan(p.y,p.x),f=step(0.,dot(v,e));
	vec2 q=v.xz/(y+.16)*.9;float c=fbm(q*1.3+TIME*.008),c2=fbm(q*1.3+normalize(e.xz-v.xz*.5+.001)*.12+TIME*.008);
	float nub=smoothstep(.42,.72,c)*smoothstep(.015,.14,y);float orlo=clamp((c-c2)*5.+.35,0.,1.);
	vec3 cn=mix(vec3(.035,.016,.035),vec3(.75,.24,.13),orlo*(.35+.65*exp(-r*1.6)*f));s=mix(s,cn,nub*.72);
	float raggi=.55+.45*n(vec2(a*3.2+TIME*.03,2.))+.3*n(vec2(a*11.,TIME*.05));
	float cor=f*exp(-max(r-.085,0.)*(17./raggi));
	s+=vec3(1.6,1.15,.85)*cor*1.1+f*vec3(.5,.13,.05)*exp(-r*4.2)*.5;
	s=mix(s,vec3(.004,.002,.008),f*(1.-smoothstep(.082,.0865,r)));
	s+=f*vec3(3.,1.5,.9)*smoothstep(.0055,0.,abs(r-.087))*.8;
	vec3 g=mix(vec3(.55,.74,.9),vec3(.06,.24,.6),smoothstep(0.,.55,y));g=mix(g,vec3(.95),nub*.4);g+=f*vec3(1.,.93,.8)*(exp(-r*7.)*.8+6.*(1.-smoothstep(.05,.056,r)));
	COLOR=mix(s,g,giorno);
	if(v.y<0.)COLOR=mix(COLOR,mix(vec3(.05,.022,.035),vec3(.2,.34,.42),giorno),smoothstep(0.,-.12,v.y));
}
