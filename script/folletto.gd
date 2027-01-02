class_name Folletto extends Node3D
# Lo scazzamurill, che a Peschici e' un bambino morto senza battesimo. Sta al Largo Chiesa Madre: ruba qualche lacrima, scappa ridendo, sguscia di mano due volte e si stanca. Chi lo prende gli toglie lo zucchetto e sceglie.
# npc.folletto: 0 mai visto, 1 ha rubato, 2 preso, 3 zucchetto reso (il tesoro aspetta), 4 zucchetto tenuto, 5 tesoro trovato
const NOME="Lo scazzamurill"
var g; var C; var a:Attore; var st:="attesa"; var t:=0.0; var meta:=Vector3.ZERO; var salti:=0; var prese:=0; var punti:=[] # dove scappa
static func c_e(c)->bool: return Gente.passi(c,"folletto")<3 and not c.g.ha("zucchetto")
func crea(c):
	C=c; g=c.g; var q:Dictionary=C.D.folletto; punti=q.punti; var preso:=Gente.passi(C,"folletto")==2; corpo("scalzo" if preso else "folletto",Vector3(q.x,0,q.z),q.yaw)
	if preso: st="fermo"
func corpo(tipo:String,p:Vector3,y:float):
	var v:=a; a=Attore.new(); add_child(a); a.crea(g,tipo,.52,"-"); misure(a)
	a.metti(p,y); a.an.fermo=&"Idle"
	if v: v.queue_free()
static func misure(b:Attore): # testa grande, gambe e braccia corte
	b.an.alt=-.2
	for q in [["Head",1.75],["thigh_l",.78],["thigh_r",.78],["upperarm_l",.8],["upperarm_r",.8]]: b.sk.set_bone_pose_scale(b.sk.find_bone(q[0]),Vector3.ONE*q[1])
func passa(s:String): st=s; t=0
func ride(): a.suona("v_folletto",1.15,-3.0)
func regole(dt:float):
	if a==null: return
	var P=g.P; var d:=a.dist(P); t+=dt; a.sp=0
	match st:
		"attesa":
			if d<14: guarda(P.position,dt)
			if P.st in ["dead","rest"] or not g.in_pace(): pass
			elif Gente.passi(C,"folletto")==0 and d<7: ride(); passa("ruba")
			elif Gente.passi(C,"folletto")==1 and d<4.5: fuggi()
		"ruba":
			corri(P.position,7.6,dt)
			if d<.95: fruga()
			elif t>4 or P.st in ["dead","rest"]: passa("attesa")
		"scappa":
			var m:=Vector3(meta.x-a.position.x,0,meta.z-a.position.z).normalized(); var via:Vector3=(a.position-P.position)/maxf(d,.1); var sc:=clampf((3.6-.25*salti-d)/2,0,1) # scarta di lato chi gli sta addosso
			if sc>0 and m.dot(via)<.5: var la:=Vector3(m.z,0,-m.x); m=(m+la*signf(la.dot(via)+.001)*sc*1.6).normalized()
			corri(a.position+m,velocita(),dt)
			if Vector2(meta.x-a.position.x,meta.z-a.position.z).length()<.5 or t>4 or t>.3 and a.bloccato: ride(); passa("ride")
		"ride": # piu' e' stanco, piu' tarda a ripartire
			guarda(P.position,dt)
			if t>.05+salti*.1 and d<maxf(3,6.4-.5*salti) or t>1.3+salti*.2 and d<9: fuggi()
		"via":
			if t>.5: sparisci(); return
	a.fisica(dt)
func velocita()->float: return maxf(3.8,7.0-.4*salti)
func guarda(p:Vector3,dt:float): a.yaw=lerp_angle(a.yaw,atan2(p.x-a.position.x,p.z-a.position.z),1-exp(-dt*9))
func corri(p:Vector3,v:float,dt:float):
	var q:=Vector2(p.x-a.position.x,p.z-a.position.z)
	if q.length()<.05: return
	q=q.normalized()*v*dt; a.spingi(q.x,q.y); a.yaw=lerp_angle(a.yaw,atan2(q.x,q.y),1-exp(-dt*16)); a.sp=v
func fruga():
	var s:Dictionary=g.S; var n:=mini(150,int(s.tears*.2)); s.tears-=n; s.npc.refurtiva=n; Gente.avanza(C,"folletto",1); g.sfx("pick",1.4); g.scuoti(.15); g.lampi.getta(g.P.mid(.9),14,Color(.8,1.6,2.2),3,.6,4,.03); g.salva()
	g.msg((Lingua.t("Lo scazzamurill ti ha preso %d lacrime. Rincorrilo e strappagli lo zucchetto!")%n) if n else Lingua.t("Lo scazzamurill ti ha frugato in tasca. Non c'era niente, e ride lo stesso. Strappagli lo zucchetto!"),6); fuggi()
# il posto piu' lontano da chi insegue, senza passargli davanti
func fuggi():
	var b=null; var bk:=-99.0; var o:=Vector2(a.position.x,a.position.z); var p:=Vector2(g.P.position.x,g.P.position.z)
	for q in punti:
		var m:=Vector2(q[0],q[1])
		if m.distance_to(o)<3 or not libera(o,m): continue
		var k:=minf(10,m.distance_to(p))+2*minf(3,Geometry2D.get_closest_point_to_segment(p,o,m).distance_to(p))
		if k>bk: bk=k; b=m
	if b==null: b=Vector2(punti[0][0],punti[0][1])
	meta=Vector3(b.x,0,b.y); salti+=1; passa("scappa")
func libera(o:Vector2,m:Vector2)->bool:
	for f in C.D.focare:
		if Geometry2D.get_closest_point_to_segment(Vector2(f.x,f.z),o,m).distance_to(Vector2(f.x,f.z))<1.4: return false
	var n:=ceili(o.distance_to(m)/.4)
	for i in range(1,n+1):
		var q:=o.lerp(m,float(i)/n)
		if g.T.dist(q.x,q.y)<.35: return false
	return true
func azione():
	if a==null or a.dist(g.P)>2.0: return null
	if st in ["scappa","ride"]: return [Lingua.t("Strappagli lo zucchetto"),prendi]
	if st=="fermo": return [Lingua.t("Parla con lo scazzamurill"),parla]
	return null
func sguscia(): # sbuffo, e ricompare dall'altra parte
	var b:Array=punti[0]; prese+=1; salti+=1
	for q in punti:
		if C.d2(q[0],q[1])>C.d2(b[0],b[1]): b=q
	g.lampi.getta(a.mid(.8),18,Color(1.6,.5,.4),2.5,.6,1,.03); g.polvere(a.position,10); a.metti(Vector3(b[0],0,b[1]),a.yaw); a.yaw=a.verso(g.P); g.lampi.getta(a.mid(.8),18,Color(1.6,.5,.4),2.5,.6,1,.03); ride(); passa("ride")
	g.msg(Lingua.t("Ti è sgusciato di mano!") if prese==1 else Lingua.t("Lo zucchetto ti è scivolato tra le dita. Ma ha il fiatone."),3)
func prendi():
	if prese<2: sguscia(); return
	Gente.avanza(C,"folletto",2); g.S.tears+=g.S.npc.get("refurtiva",0); g.S.npc.refurtiva=0; a.suona("v_folletto",1.35,-3.0); g.lampi.getta(a.mid(),12,Color(2.4,.4,.3),2.5,.6,4,.03)
	corpo("scalzo",a.position,a.verso(g.P)); passa("fermo"); g.salva(); parla()
func dice(r:Array,o:={}): g.M.dialogo({n=NOME,r=r}.merged(o))
func parla():
	C.chi=a; g.mira=null; g.P.vis.visible=false
	dice([Lingua.t("No, lo zucchetto no! È mio. È l'unica cosa che mi hanno messo."),Lingua.t("Le lacrime tienile, eccole. Volevo solo giocare. L'acqua in testa non me l'hanno fatta in tempo, e chi non ha l'acqua non ha il nome. E chi non ha il nome nessuno lo chiama a giocare."),Lingua.t("La notte mi siedo sul petto di chi dorme, per stare al caldo. E chi dorme parla: io so dove stanno i tesori. Se mi ridai lo zucchetto, te ne dico uno.")],{s=func(): return [[Lingua.t("Ridagli lo zucchetto."),rendi],[Lingua.t("Tieniti lo zucchetto."),tieni]]})
func rendi():
	Gente.avanza(C,"folletto",3); corpo("folletto",a.position,a.yaw); C.chi=a; ride(); C.posa_tesoro(); passa("via")
	dice([Lingua.t("Me l'hai ridato! Di solito i grandi lasciano le cose e scendono le scale."),Lingua.t("Sotto il trabucco, dove hai acceso il primo fuoco. Pochi passi più in là, dalla parte degli scogli. Ci hai camminato sopra e non te ne sei accorto!")])
func tieni():
	Gente.avanza(C,"folletto",4); passa("via")
	dice([Lingua.t("Allora ho freddo in testa. Quando torna la notte vengo da te, e mi siedo sul petto tuo.")],{f=C.trova.bind("zucchetto")})
func sparisci(): g.lampi.getta(a.mid(.8),22,Color(1.6,.5,.4),2.5,.7,1,.03); g.polvere(a.position,14); a.suona("v_folletto",1.1,-5.0); a.queue_free(); a=null
func disegna(dt:float):
	if a==null: return
	var gi:bool=g.modo=="gioco"
	if not gi: a.p0=a.position; a.sp=0; a.yaw=lerp_angle(a.yaw,a.verso(g.P),1-exp(-dt*6))
	a.vis.visible=a.dist(g.P)<70; a.disegna(dt,dt,Engine.get_physics_interpolation_fraction() if gi else 1.0)
	if st=="ride": a.vis.global_position.y+=absf(sin(t*11))*.09 # saltella dalle risate
