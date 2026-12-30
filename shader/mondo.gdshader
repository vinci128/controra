shader_type spatial;
render_mode cull_disabled;
// Muri, terra e rocce del mondo: colore per vertice, grana triplanare, colature, muschio e umidita'
uniform sampler2D grana:repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D rilievo:repeat_enable,filter_linear_mipmap_anisotropic,hint_normal;
uniform float muschio=.6; uniform float umido=0.; uniform float mare=-50.; uniform float tono=.92; uniform vec3 polvere:source_color=vec3(.45,.2,.12); uniform float quota_polvere=-50.;
varying vec3 w; varying vec3 nw;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;nw=normalize(mat3(MODEL_MATRIX)*NORMAL);}
void fragment(){
	vec3 b=pow(abs(nw),vec3(4.));b/=b.x+b.y+b.z;vec3 p=w*.3;
	float g=texture(grana,p.zy).r*b.x+texture(grana,p.xz).r*b.y+texture(grana,p.xy).r*b.z;
	float g2=texture(grana,p.zy*5.3).r*b.x+texture(grana,p.xz*5.3).r*b.y+texture(grana,p.xy*5.3).r*b.z;
	float G=texture(grana,w.xz*.021+w.y*.013).r;
	vec3 c=COLOR.rgb;float lum=dot(c,vec3(.3,.5,.2));float calce=smoothstep(.45,.75,lum);
	vec3 nx=texture(rilievo,p.zy*2.6).xyz*2.-1.,ny=texture(rilievo,p.xz*2.6).xyz*2.-1.,nz=texture(rilievo,p.xy*2.6).xyz*2.-1.;
	vec3 nf=FRONT_FACING?nw:-nw;vec3 N=nf+(vec3(0.,nx.y,nx.x)*b.x+vec3(ny.x,0.,ny.y)*b.y+vec3(nz.x,nz.y,0.)*b.z)*mix(mix(.2,.42,abs(nw.y)),.13,calce);
	c*=tono*(.66+.44*g+.26*g2)*(.82+.36*G);
	float lato=1.-abs(nw.y),su=smoothstep(.45,.85,nw.y);
	float col=smoothstep(.55,.75,texture(grana,vec2((w.x+w.z)*.23,w.y*.035)).r)*smoothstep(.35,.65,G);c*=1.-lato*col*mix(.16,.26,calce)*step(.05,muschio);
	c=mix(c,mix(vec3(.055,.06,.022),vec3(.10,.085,.03),g2),su*smoothstep(.52,.72,g*.6+G*.45)*muschio*(1.-calce*.6));
	float lo=smoothstep(quota_polvere+1.3+g,quota_polvere,w.y);c=mix(c,polvere*(.5+.5*g),lo*.4*lato);
	float on=.2*sin(TIME*.55+w.x*.12+w.z*.09),bag=1.-smoothstep(mare+.2+on,mare+1.1+on*.6+g*.8,w.y);
	float U=max(bag,umido*smoothstep(.5,.72,G*.5+g*.55+su*.12));c*=mix(1.,.45,U);
	ALBEDO=c;ROUGHNESS=mix(.94,.22,U);SPECULAR=mix(.25,.55,U);NORMAL=normalize((VIEW_MATRIX*vec4(normalize(N),0.)).xyz);
}
