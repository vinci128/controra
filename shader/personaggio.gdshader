shader_type spatial;
// Pelle e stoffa del brigante, pietra dei marinai: rilievo fine sopra le facce piatte
uniform float pietra=0.0;
uniform vec3 occhi:source_color=vec3(1.);
uniform vec3 lampo=vec3(0.);
uniform float crepe=0.0;
uniform float svanisci=0.0; uniform vec3 tinta=vec3(1.);
varying vec3 q; varying float al;
float h(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float no(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
void vertex(){q=CUSTOM0.xyz;q=VERTEX;al=COLOR.a;}
void fragment(){
	float g=no(q*(pietra>.5?26.:60.))*.6+no(q*(pietra>.5?70.:140.))*.4;
	vec3 c=COLOR.rgb*mix(1.,.62+.62*g,pietra>.5?1.:.45);
	if(svanisci>0.&&no(q*14.)<svanisci)discard;
	c*=tinta;ALBEDO=c;ROUGHNESS=mix(.82,.93,pietra);SPECULAR=.35;
	vec3 e=lampo;
	if(al<.5){ALBEDO=vec3(.02);e+=occhi*2.6;}
	if(pietra>.5){float k=abs(no(q*7.)-.5)+abs(no(q*17.+3.)-.5)*.35;e+=occhi*crepe*smoothstep(.055,.0,k)*(1.2+.5*sin(TIME*3.));}
	EMISSION=e;
	RIM=.25;RIM_TINT=.4;
}
