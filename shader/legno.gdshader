shader_type spatial;
// Legno, ferro e corda delle cose: vene lungo il pezzo nel legno chiaro, ruggine in quello che e' quasi nero (ferro)
uniform sampler2D grana:repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 w; varying vec3 nw;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;nw=normalize(mat3(MODEL_MATRIX)*NORMAL);}
#if CURRENT_RENDERER == RENDERER_MOBILE
// telefoni: pochissime letture, una sola faccia della grana
void fragment(){
	vec3 an=abs(nw);vec2 p=an.y>an.x&&an.y>an.z?w.xz:an.x>an.z?w.zy:w.xy;vec3 c=COLOR.rgb;float ferro=1.-smoothstep(.012,.022,dot(c,vec3(.3,.5,.2))),v=texture(grana,p*mix(vec2(3.4,.35),vec2(2.3),ferro)).r;
	ALBEDO=mix(c*(.62+.76*v),mix(c*(.8+.6*v),vec3(.105,.045,.02),smoothstep(.55,.72,v)*.75),ferro);ROUGHNESS=mix(.86,.7,ferro);SPECULAR=.35;
}
#else
void fragment(){
	vec3 b=pow(abs(nw),vec3(4.));b/=b.x+b.y+b.z;vec3 c=COLOR.rgb;float lum=dot(c,vec3(.3,.5,.2)),ferro=1.-smoothstep(.012,.022,lum);float vic=1.-smoothstep(10.,34.,length(VERTEX));
	float v=texture(grana,w.zy*vec2(3.4,.35)).r*b.x+texture(grana,w.xz*vec2(3.4,.35)).r*b.y+texture(grana,w.xy*vec2(3.4,.35)).r*b.z;
	float g=texture(grana,w.zy*2.3).r*b.x+texture(grana,w.xz*2.3).r*b.y+texture(grana,w.xy*2.3).r*b.z;
	vec3 le=c*mix(1.,.62+.76*v,.4+.6*vic)*(1.-.4*vic*(1.-smoothstep(0.,.03,abs(v-.5))));vec3 fe=mix(c*(.8+.6*g),vec3(.105,.045,.02),smoothstep(.55,.72,g)*.75);
	ALBEDO=mix(le,fe,ferro);ROUGHNESS=mix(.86,.55+.35*g,ferro);METALLIC=ferro*.35;SPECULAR=.35;
}
#endif
