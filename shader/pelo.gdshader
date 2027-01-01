shader_type spatial;
// il pelo del lago di Varano: da sopra uno specchio scuro, da sotto un cielo d'acqua
render_mode unshaded,cull_disabled,shadows_disabled;
uniform sampler2D onde:repeat_enable,hint_normal; uniform sampler2D grana:repeat_enable; uniform float giorno=0.;
uniform vec3 fondo_a=vec3(.01,.07,.09); uniform vec3 fondo_b=vec3(.10,.42,.42); uniform vec2 sole=vec2(6.,5470.);
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 a=texture(onde,w.xz*.045+vec2(TIME*.012,TIME*.009)).xy*2.-1.,b=texture(onde,w.xz*.12-vec2(TIME*.02,-TIME*.014)).xy*2.-1.;vec2 n=a+b;
	vec3 V=normalize(w-CAMERA_POSITION_WORLD);
	if(V.y>0.){ // da sotto
		float g=texture(grana,w.xz*.05+n*.05+TIME*.006).r,h=texture(grana,w.xz*.11-n*.07-TIME*.008).r;float c=pow(clamp(1.-abs(g-h)*5.,0.,1.),5.);
		float s=exp(-length(w.xz-sole+n*9.)*.045);ALBEDO=mix(fondo_a,fondo_b,.28+.5*s)+vec3(.35,.75,.68)*c*(.25+1.1*s)+vec3(1.,.72,.4)*pow(s,5.)*1.3;
	}else{ // da sopra: cielo riflesso e scaglie di luce
		float f=pow(1.-clamp(-V.y,0.,1.),4.);float q=smoothstep(.55,.9,texture(grana,w.xz*.3+n*.3).r*(1.+n.x));ALBEDO=mix(fondo_a*.6,vec3(.42,.22,.24),f*.8+.06*n.y)+vec3(.9,.5,.3)*q*f*.5;
	}
}
