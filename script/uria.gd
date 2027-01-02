class_name Uria extends Node3D
# Uria, sotto il lago di Varano: l'acqua sopra la testa, i pesci, le tre campane che aprono il cancello del re, il sandalo che ci porta da Peschici
# npc: uria_0, uria_1, uria_2 le campane suonate, nunzia 0..2. La scena la costruisce strumenti/costruisci_uria.gd
const CAMPANE=[[-41.5,5498.5],[3.0,5477.2],[39.0,5503.0]]; const TONO=[.62,.5,.74]
var C; var g; var cam:=[]; var pesci:MultiMeshInstance3D; var rot:=[]; var dentro:=-1.0; var ce:=-1
func suonate()->int: return [0,1,2].filter(func(i): return C.S() and C.S().npc.get("uria_%d"%i,0)>0).size()
func crea(cose):
	C=cose; g=C.g
	if g.zona=="peschici": sandalo(59.0,-641.6,1.5,1.28,.36) # tirato in secca sul pendio
	if g.zona!="uria": return
	sandalo(-2.9,5400.6,.25,-.03)
	for i in 3: _campana(i)
	_pesci(); g.aria.riempi.shadow_enabled=false
func sandalo(x:float,z:float,giro:float,y:float,giu:=0.0): # la barca del lago: fondo piatto, prua alta, un palo per spingere
	var q:=Geo.new(false,6); q.varia=.06; var L:=Geo.col(0x3a2c24); var B:=Geo.col(0x6a5038); var V:=[]
	for i in 7: var u:=i/6.0*2-1; var w:=.62*(1-.55*pow(absf(u),2.4)); var su:=.42+.34*u*u; V.append([Vector3(-w,su,u*2.9),Vector3(-w*.7,.12*u*u,u*2.7),Vector3(w*.7,.12*u*u,u*2.7),Vector3(w,su,u*2.9)])
	for i in 6: for j in 3: var a:Vector3=V[i][j]; var b:Vector3=V[i+1][j]; var c:Vector3=V[i+1][j+1]; var d:Vector3=V[i][j+1]; q.tri(a,b,d,L); q.tri(b,c,d,L); q.tri(a,d,b,B); q.tri(b,d,c,B)
	for u in [-1.2,.9]: q.scatola(Transform3D(Basis(),Vector3(0,.36,u)),Vector3(1.05,.05,.3),B)
	q.tubo([[Vector3(.3,.5,-2.4),Vector3(.03,0,0),Vector3(0,.03,0),B],[Vector3(-.15,.55,2.5),Vector3(.03,0,0),Vector3(0,.03,0),B]],5)
	var m:=MeshInstance3D.new(); m.mesh=q.mesh(C._mat(.1)); add_child(m); m.position=Vector3(x,y,z); m.rotation=Vector3(giu,giro,.03)
func _campana(i:int):
	var p:=Vector3(CAMPANE[i][0],g.T.quota(CAMPANE[i][0],CAMPANE[i][1]-1.0),CAMPANE[i][1]); var n:=Node3D.new(); add_child(n); n.position=p; var q:=Geo.new(false,4); q.varia=.06; var L:=Geo.col(0x4a3a30); var O:=Geo.col(0x6f7a52); var O2:=Geo.col(0x8a6a38)
	for s in [-1,1]: q.scatola(Transform3D(Basis(),Vector3(s*1.15,1.4,0)),Vector3(.24,3.1,.24),L); q.scatola(Transform3D(Basis(Vector3.BACK,s*.7),Vector3(s*.85,2.6,0)),Vector3(.12,.8,.12),L)
	q.scatola(Transform3D(Basis(),Vector3(0,2.95,0)),Vector3(3.0,.24,.28),L); var m:=MeshInstance3D.new(); m.mesh=q.mesh(C._mat(.12)); n.add_child(m)
	var b:=Node3D.new(); b.position.y=2.82; n.add_child(b); var k:=Geo.new(false,5); k.varia=.07; var A:=func(y,r,c): return [Vector3(0,y,0),Vector3(0,0,r),Vector3(r,0,0),c]
	k.tubo([A.call(-1.25,.62,O2),A.call(-1.15,.57,O),A.call(-.85,.44,O),A.call(-.45,.36,O2),A.call(-.2,.3,O),A.call(-.08,.14,O)],14); k.tubo([A.call(-.08,.07,O2),A.call(.06,.07,O2)],6); k.sasso(Transform3D(Basis().scaled(Vector3.ONE*.12),Vector3(0,-1.3,0)),L,1,0); var mb:=MeshInstance3D.new(); mb.mesh=k.mesh(C._mat(.3)); b.add_child(mb)
	var l=null
	if C.S()==null or C.S().npc.get("uria_%d"%i,0)==0: l=C.alone(Color(.5,1,.85),1.1,3.2); n.add_child(l)
	cam.append({n=n,b=b,l=l,t=-9.0})
func azione():
	if g.zona!="uria" or not g.in_pace(): return null
	for i in cam.size(): if C.d2(CAMPANE[i][0],CAMPANE[i][1])<2.3 and C.S().npc.get("uria_%d"%i,0)==0: return [Lingua.t("Suona la campana"),suona.bind(i)]
	return null
func suona(i:int):
	var s=C.S(); s.npc["uria_%d"%i]=1; var c=cam[i]; c.t=g.now; if c.l: c.l.queue_free(); c.l=null
	g.sfx("bell",TONO[i],2); g.X.onda(c.n.position,7,Color(.5,1.3,1.1)); g.scuoti(.25); var n:=suonate()
	g.poi(1.3,g.sfx.bind("bell",TONO[i]*.5,-8)); g.lampi.getta(c.n.position+Vector3.UP*2,40,Color(.7,1.7,1.6),3,1.6,2.5,.04)
	for e in g.E: if e.st!="dead" and g.P.dist(e)<14 and not e.mini: e.barcolla()
	if n<3: g.msg(["",Lingua.t("Il suono sale piano, come una bolla. Da un'altra parte della città una campana risponde da sola."),Lingua.t("Due. I pesci si sono voltati tutti dalla stessa parte. Ne manca una.")][n],6)
	else: g.poi(2.4,_apri)
	g.salva()
func _apri():
	var s=C.S(); if not s.porte.has("uria"): s.porte.append("uria")
	g.T.cancello(20,false); g.sfx("grind",.45,0); g.scuoti(.5); g.sfx("v_tauro",.9,-6); g.salva(); g.msg(Lingua.t("Tre campane. In fondo al foro il cancello del re si apre, e qualcosa, là dietro, muggisce."),7)
	for p in C.por: if p.q.id=="uria": C._gira(p)
# ---- acqua ----
func _pesci():
	var q:=Geo.new(false,3); q.varia=.05; var A:=Geo.col(0xb8c4c4); var D:=Geo.col(0x5a747c)
	q.tubo([[Vector3(0,0,.24),Vector3(.008,0,0),Vector3(0,.012,0),D],[Vector3(0,0,.12),Vector3(.032,0,0),Vector3(0,.06,0),A],[Vector3(0,0,-.06),Vector3(.026,0,0),Vector3(0,.055,0),A],[Vector3(0,0,-.2),Vector3(.008,0,0),Vector3(0,.016,0),D],[Vector3(0,0,-.3),Vector3(.004,0,0),Vector3(0,.075,0),D]],6)
	var mm:=MultiMesh.new(); mm.transform_format=1; mm.mesh=q.mesh(C._mat(.2)); mm.instance_count=110; pesci=MultiMeshInstance3D.new(); pesci.multimesh=mm; pesci.cast_shadow=0; pesci.custom_aabb=AABB(Vector3(-70,-12,5430),Vector3(140,12,150)); add_child(pesci); var r:=RandomNumberGenerator.new(); r.seed=5
	for b in 11: # branchi che girano in tondo sopra le strade
		var c:=Vector3(r.randf_range(-40,40),r.randf_range(-6.2,-2.0),r.randf_range(5446,5560)); var ra:=r.randf_range(4,11); var v:=r.randf_range(.12,.3)*(1 if b%2 else -1)
		for i in 10: rot.append([c+Vector3(0,r.randf_range(-.7,.7),0),ra+r.randf_range(-.9,.9),r.randf_range(0,.9)+b,v,r.randf_range(.8,1.7)])
func disegna(dt:float):
	if g.zona!="uria" or not pesci: return
	for i in rot.size(): var q:Array=rot[i]; var a:float=q[2]+g.now*q[3]; var p:Vector3=q[0]+Vector3(sin(a)*q[1],.25*sin(g.now*.7+i),cos(a)*q[1]*1.3); var y:=a+(PI/2 if q[3]>0 else -PI/2)+.16*sin(g.now*7+i*2); pesci.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,y).scaled(Vector3.ONE*q[4]),p))
	for c in cam: var u:float=g.now-c.t; c.b.rotation.x=sin(u*3.1)*.75*exp(-u*.35) if u<14 else sin(g.now*.6+c.n.position.x)*.03
	# fuori dall'acqua l'aria e' quella della sera: si cambia quando la telecamera passa il pelo
	var u:=smoothstep(-.25,.35,g.cam.global_position.y); var L:Dictionary=g.aria.L
	if absf(u-dentro)<.002: return
	var a:Environment=g.amb; var f:Dictionary=L.fuori; a.fog_density=lerpf(L.nebbia[3],f.nebbia[3],u); a.fog_light_color=Aria.col(L.nebbia).lerp(Aria.col(f.nebbia),u); a.volumetric_fog_density=lerpf(L.fumo[3],f.fumo[3],u); a.volumetric_fog_albedo=Aria.col(L.fumo).lerp(Aria.col(f.fumo),u); a.ambient_light_color=Aria.col(L.amb).lerp(Aria.col(f.amb),u); a.ambient_light_energy=lerpf(L.amb[3],f.amb[3],u); g.soleN.light_color=Aria.col(L.sole).lerp(Aria.col(f.sole),u); a.tonemap_exposure=lerpf(L.esp,f.esp,u)
	var c:int=1 if u>.5 else 0
	if ce>=0 and c!=ce: g.sfx("v_acqua",1.0,-7); g.lampi.getta(g.P.mid(1.2),40,Color(.7,1.6,1.6),2.4,1.1,2.4 if c==0 else -4.0,.04); if c==0: g.consiglio("uria",Lingua.t("Si respira. Nel sogno di chi è affogato l'acqua pesa, ma non entra."))
	ce=c; dentro=u
