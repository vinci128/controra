shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,depth_draw_never,shadows_disabled;
// I monti dall'altra parte del mare: un profilo diritto e, sopra, lo stesso alla rovescia. Tremano e non toccano l'acqua
uniform float vista=0.;
float h(float x){return fract(sin(x*127.1)*43758.5453);}
float n(float x){float i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(h(i),h(i+1.),f);}
float cresta(float x){return .10+.30*pow(n(x*9.+1.),1.6)+.13*n(x*23.+3.)+.05*n(x*61.)+.02*n(x*150.);}
void fragment(){
	float x=UV.x,y=1.-UV.y,t=TIME*.12;x+=.0016*sin(y*60.+TIME*.9)+.0009*sin(y*140.-TIME*1.7);
	float c=cresta(x),so=smoothstep(c,c-.012,y)*smoothstep(0.,.07,y),c2=.97-cresta(x+.004)*.66,ro=smoothstep(c2,c2+.02,y)*smoothstep(1.,.86,y);
	float ponte=smoothstep(.55,.75,n(x*26.+t))*step(c,y)*step(y,c2)*.22; // colonne di foschia che uniscono i due
	float a=max(max(so,ro*.62),ponte)*smoothstep(0.,.16,UV.x)*smoothstep(1.,.84,UV.x)*(.75+.25*n(x*9.-t*2.));
	float f=1.-smoothstep(c-.10,c,y);ALBEDO=mix(vec3(.035,.07,.13),vec3(.10,.13,.21),clamp(y*1.2,0.,1.))+vec3(.03,.06,.06)*f;ALPHA=a*vista*.86;
}
