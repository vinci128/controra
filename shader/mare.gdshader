shader_type spatial;
render_mode cull_disabled,depth_draw_always;
#if CURRENT_RENDERER != RENDERER_MOBILE
uniform sampler2D prof:hint_depth_texture,filter_linear_mipmap; uniform sampler2D schermo:hint_screen_texture,filter_linear_mipmap;
#endif
uniform sampler2D onde:repeat_enable,hint_normal; uniform sampler2D grana:repeat_enable; uniform float giorno=0.; uniform vec2 riva=vec2(14.,54.); uniform float mosso=0.; uniform float lago=0.; /* 1: acqua ferma, senza onde lunghe ne' schiuma */ uniform vec3 fondo_a=vec3(.012,.018,.035); uniform vec3 fondo_b=vec3(.05,.10,.10);
varying vec3 w; varying float cr;
vec3 onda(vec2 p,vec2 d,float l,float a,float t){float k=TAU/l,f=k*(dot(d,p)-sqrt(9.8/k)*t*.55);return vec3(-d.x*a*cos(f)*.6,a*sin(f),-d.y*a*cos(f)*.6);}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;float t=TIME;
	float lon=smoothstep(4.,40.,length(vec2(max(w.x-riva.x,0.),max(w.z-riva.y,0.))));float q=max(.35+.65*lon,mosso)*(1.-.88*lago)*smoothstep(0.,.22,min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y))); /* verso il bordo l'onda si spegne: oltre il mare e' piatto */
	vec3 o=onda(w.xz,normalize(vec2(-.75,-.65)),19.,.24*q,t)+onda(w.xz,normalize(vec2(-.95,-.2)),11.,.13*q,t+4.)+onda(w.xz,normalize(vec2(-.3,-.9)),6.3,.06*q,t+1.);
	cr=o.y;VERTEX+=o;w+=o;}
void fragment(){
	vec3 fn=normalize(cross(dFdy(w),dFdx(w)));if(fn.y<0.)fn=-fn;
	vec3 a=texture(onde,w.xz*.07+vec2(TIME*.018,TIME*.011)).xyz*2.-1.,b=texture(onde,w.xz*.19-vec2(TIME*.03,-TIME*.016)).xyz*2.-1.;
	vec3 N=normalize(fn+vec3(a.x+b.x,0.,a.y+b.y)*.32);NORMAL=normalize((VIEW_MATRIX*vec4(N,0.)).xyz);
	
#if CURRENT_RENDERER == RENDERER_MOBILE
	vec3 V=normalize((INV_VIEW_MATRIX*vec4(-VIEW,0.)).xyz);float fondo=2.6;vec3 sotto=vec3(0.);
#else
	float d=texture(prof,SCREEN_UV).r;vec4 u=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,d,1.);float z=-u.z/u.w,sp=max(z+VERTEX.z,0.);
	vec3 V=normalize((INV_VIEW_MATRIX*vec4(-VIEW,0.)).xyz);float fondo=sp*max(-V.y,.06);
	vec2 rif=SCREEN_UV+N.xz*.02*clamp(fondo,0.,1.);vec3 sotto=texture(schermo,rif).rgb;
#endif
	vec3 alto=mix(fondo_a,vec3(.01,.09,.14),giorno),bas=mix(fondo_b,vec3(.06,.36,.36),giorno);
	float as=1.-exp(-fondo*1.05);vec3 c=mix(sotto*mix(vec3(1.),vec3(.6,.8,.8),as),mix(bas,alto,smoothstep(.4,3.5,fondo)),as);
	float g=texture(grana,w.xz*.23+N.xz*.1).r,g2=texture(grana,w.xz*.9-TIME*.03).r;
	float riga=sin(fondo*7.-TIME*1.5+g*5.);float sch=smoothstep(.55,.0,fondo)*smoothstep(.25,.62,g2+.35*(1.-fondo*1.6))+smoothstep(.62,.95,riga)*smoothstep(1.5,.15,fondo)*smoothstep(.42,.6,g);
	sch+=smoothstep(.24,.42,cr)*smoothstep(.48,.66,g)*.55;sch=clamp(sch,0.,1.)*(1.-.9*lago);
	ALBEDO=vec3(.75,.72,.7)*sch;EMISSION=c*(1.-sch)*.9;ROUGHNESS=mix(.07,.8,sch);SPECULAR=.55;METALLIC=0.;
#if CURRENT_RENDERER != RENDERER_MOBILE
	ALPHA=smoothstep(.0,.06,fondo);
#endif

}
