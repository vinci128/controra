class_name Sogno extends Node3D
# Il finale. A Leuca suonano le due e non si sveglia nessuno: la controra la tiene ferma lo scazzamurill, seduto sul petto di tutti. Si dorme sulla sedia di Mena, lo si trova nella piazza sospesa e si gioca.
# Chi e' lo mostra lui, dopo il combattimento (`ricordo` nelle scene).
# npc.sogno: 1 ci si e' addormentati, 2 gli si e' parlato. npc.finale: 1 ha avuto un nome, 2 si e' rimasti a giocare. npc.nome: quale
const NOME="Lo scazzamurill"; const NOMI=["Elia","Michele","Nicola"]; const C0:=Vector2(0,5200); const SEDIA:=Vector2(-29.2,-490.6)
var g; var a:Attore; var cuoio:Node3D
static func nome(S)->String: return NOMI[clampi(int(S.npc.get("nome",1))-1,0,2)]
static func suonata(S)->bool: return S.boss.get("leucasia",false) and S.scene.has("campana")
# ---- dalla sedia di Mena ----
func dormi():
	g.C.saluta(); g.S.npc.sogno=maxi(1,g.S.npc.get("sogno",0)); g.S.seen[5]=true; g.S.fire=5
	g.scena("sogno",entra) if not g.S.scene.has("sogno") else g.dissolvi(func(): entra())
func entra(): g.entra("sogno"); g.popola(); g.metti(0,5166,0); g.P.riempi(); g.torna(); g.P.set_st("move"); g.hud.banner(Lingua.t("La controra"),3.4); g.sfx("bell",.62,-4); g.salva()
# ---- chi comanda qui ----
func incontro(): # la prima volta parla, poi si comincia subito
	var b=null; for e in g.E: if e.tipo=="scazzamurill": b=e
	if b==null: return
	if g.S.npc.get("sogno",0)>1: g.inizia_boss("scazzamurill"); return
	g.S.npc.sogno=2; g.C.chi=b; g.mira=null; b.verso_suo(1.1,-3); var f:int=g.S.npc.get("folletto",0)
	g.M.dialogo({n=NOME,r=[Lingua.t("Sei tu! Quello che mi ha ridato lo zucchetto. Lo sapevo che tornavi a giocare.") if f in [3,5] else Lingua.t("Sei tu. Quello col mio zucchetto in tasca. Fa niente: qui freddo non fa.") if f==4 else Lingua.t("Ti sei addormentato! Era ora. Ti guardavo da quando hai acceso il primo fuoco."),
		Lingua.t("La campana l'ho sentita pure io, una e due. Ma le campane svegliano chi dorme da solo. Questi li tengo giù io, seduto sul petto. Tutti quanti, da Peschici a Leuca."),
		Lingua.t("Alla sirena gliel'ho detto io di tenersi il batacchio. Alle due si svegliano, si alzano, e di me non si ricorda nessuno. Basta che le due non arrivano mai."),
		Lingua.t("Te ti ho lasciato sveglio apposta, te solo. Non mi riconosci? Fa niente, prima si gioca. Le regole sono facili: chi si stanca, perde.")],f=func(): g.poi(.1,g.inizia_boss.bind("scazzamurill"))})
func fase2(e): e.cresci(1); e.d.scarta=0.0; g.msg(Lingua.t("«Adesso mi siedo io!» Non riesci a riempire il petto: il fiato si accorcia."),5); e.suona("v_folletto",.6,2)
func fase3(e): e.cresci(2); g.msg(Lingua.t("«Allora li chiamo tutti!» Dai bordi della piazza arrivano i sogni degli altri."),5); e.suona("v_folletto",.85,2); g.X.giro=0
# ---- dopo: non si e' mai stancato nessuno, con lui ----
func scelta(): # anche rientrando nella partita: il posto e' sempre questo
	g.dissolvi(func(): davanti(parla))
func davanti(f:Callable): g.giornoT=0; g.giorno=0; g.luce_giorno(0); g.entra("sogno"); g.popola(); g.metti(0,5197.4,0); g.P.riempi(); g.torna(); g.P.set_st("move"); raduna({}); g.poi(1.4,f)
func posa(): # seduto per terra, di nuovo piccolo
	togli()
	if g.zona!="sogno" or not g.S.boss.get("scazzamurill",false): return
	a=Attore.new(); add_child(a); a.crea(g,"scalzo" if g.ha("zucchetto") else "folletto",.52,"-"); Folletto.misure(a); a.metti(Vector3(C0.x,0,C0.y),PI); a.an.fermo=&"Idle"
func togli():
	if is_instance_valid(a): a.queue_free()
	a=null
func parla():
	if a==null: return
	g.C.chi=a; g.mira=null; g.P.vis.visible=false
	g.M.dialogo({n=NOME,r=[Lingua.t("Aspetta. Aspetta che ho il fiatone. Con me non si era mai stancato nessuno: smettevano prima, e andavano a tavola."),
		Lingua.t("Non mi hai riconosciuto nemmeno adesso. Te lo faccio vedere. Io me lo ricordo bene: ero sveglio solo io.")],f=func(): g.poi(.1,func(): g.scena("ricordo",davanti.bind(chiede)))})
func chiede():
	if a==null: return
	g.C.chi=a; g.mira=null; g.P.vis.visible=false
	g.M.dialogo({n=NOME,r=[Lingua.t("Io le due le ho aspettate. Quando sono suonate era tardi."),
		Lingua.t("Allora questa volta le ho fermate io. Finché è l'una, tu stai ancora per le scale. E uno che sta per le scale si può sempre girare, papà."),
		Lingua.t("Adesso ti svegli, e io torno dietro la porta. Chi non ha il nome, non ha neanche l'indirizzo.")],
		s=func(): return [[Lingua.t("Ti do un nome."),quale],[Lingua.t("Resto a giocare."),resta]]})
func quale(): g.M.dialogo({n=NOME,r=[Lingua.t("Un nome? Mio? Me lo dovevi da sette anni. E che nome?")],s=func(): return [[Lingua.t("Elia, come il santo di Peschici."),battezza.bind(1)],[Lingua.t("Michele, come l'Arcangelo."),battezza.bind(2)],[Lingua.t("Nicola, che è di tutti."),battezza.bind(3)]]})
func battezza(i:int):
	g.S.npc.nome=i; g.S.npc.finale=1; var n:String=NOMI[i-1]; g.salva()
	g.M.dialogo({n=n,r=["%s."%n,Lingua.t("%s. %s. Allora se dalla finestra chiamano %s, quello sono io.")%[n,n,n],Lingua.t("Fammi l'acqua in testa, prima che si svegliano. Però piano, che è fredda.")],f=func(): g.poi(.1,chiudi)})
func resta():
	g.S.npc.finale=2; g.salva()
	g.M.dialogo({n=NOME,r=[Lingua.t("Davvero? ... Davvero davvero?"),Lingua.t("Allora conto io. Tu nasconditi, ma non lontano. Il pomeriggio è lungo, l'ho fatto lungo apposta.")],f=func(): g.poi(.1,chiudi)})
func chiudi():
	var buono:bool=g.S.npc.get("finale",0)==1; var L:Array=Terreno.gioco().scene["risveglio" if buono else "resta"].duplicate(true); var n:=nome(g.S)
	quadri(L,buono)
	for q in L: q.t=q.t.replace("NOME",n)
	g.S.scene.append("risveglio" if buono else "resta"); g.mira=null; g.M.scena(L,g.fine)
# ---- chi si e' aiutato lungo la strada: `aiuti` di gioco.json. Chiama da sveglio quando lo scazzamurill chiama i sogni, e alla fine scende in piazza ----
static func aiutati(S)->Array: return Terreno.gioco().aiuti.filter(func(q): return S.npc.get(q.npc,0) in q.val.map(func(x): return int(x)))
func aiuto():
	var A:=aiutati(g.S); if A.is_empty(): return
	g.poi(5.2,func():
		if g.boss==null or g.P.st=="dead": return
		g.P.hp=minf(g.vita(),g.P.hp+g.vita()*minf(.6,.1*A.size())); g.sfx("heal"); g.P.bagliore(Color(1.4,1.1,.6),1.2); g.lampi.getta(g.P.mid(),12+6*A.size(),Color(2.4,1.8,.8),2.6,1.1,-1.2,.035)
		g.msg(Lingua.t("Ma da fuori qualcuno ti chiama per svegliarti: %s. Ti torna il fiato.")%elenco(A.map(func(q): return q.n)),7))
static func elenco(L:Array)->String: return L[0] if L.size()==1 else ", ".join(L.slice(0,-1))+Lingua.t(" e ")+L[-1]
func quadri(L:Array,buono:bool): # le scene in piu' del finale. Le leggende salutano dalla piazza sospesa e svaniscono col sogno; la gente vera scende in piazza, con le sedie gia' a terra
	var A:=aiutati(g.S); var turno:Array=Terreno.gioco().scene["turno" if buono else "turno_resta"] if g.S.npc.get("nunziata",0)>0 and not (buono and g.S.npc.get("campanaccio",0)==3) else []
	for q in turno: var T:=Terreno.di("umbra"); var y:=T.quota(q.p[0],q.p[1]); var w:Dictionary=q.duplicate(true); w.c[1]+=y; w.g[1]+=y; L.insert(L.size()-1,w)
	if A.is_empty(): return
	if not buono: L.insert(2,{p=[-26,-488],c=[-31.6,29.4,-484.6],g=[-24,28.4,-492],t=Lingua.t("Sotto la finestra ti chiamano: %s. Chiamano piano, come si chiama uno che dorme. Tu li senti, e conti fino a cento.")%elenco(A.map(func(q): return q.n))}); return
	var V:=A.filter(func(q): return not q.has("sogno")); var O:=A.filter(func(q): return q.has("sogno")); var testo:=func(G): return " ".join(G.map(func(q): return q.t))
	if V:
		var k:=0; while not L[k].has("sedie"): k+=1
		L.insert(k+1,{p=[-26,-488],c=[-25.5,29.3,-481.2],g=[-23.6,28.2,-489.5],chi=V,dove=[-22.3,-488.6,0],sedie=L[k].sedie,giu=1,t=Lingua.t("In piazza arriva chi hai incontrato per strada. ")+testo.call(V)})
	if O: L.insert(2,{p=[0,5200],c=[0,2.3,5193.6],g=[0,1.0,5203],chi=O,dove=[0,5203.6,PI],svanisce=1,t=Lingua.t("Dal bordo della piazza salutano anche i sogni. ")+testo.call(O)})
var folla:=[]; var svanisce:=-1.0; var fagotto:Node3D
func raduna(q:Dictionary):
	for x in folla: if is_instance_valid(x): x.queue_free()
	if is_instance_valid(fagotto): fagotto.queue_free()
	fagotto=null; folla=[]; svanisce=0.0 if q.has("svanisce") else -1.0; var L:Array=q.get("chi",[]); var n:=0
	for w in L: n+=w.chi.size()
	var i:=0
	for w in L: for t in w.chi: var x:=Attore.new(); add_child(x); x.crea(g,t,1.0,"-"); var u:=(i+.5)/n*2-1; var v:=-1.0 if q.dove[2] else 1.0; x.metti(Vector3(q.dove[0]-u*3.3*v,0,q.dove[1]+(-.9*(i%2)+absf(u)*.8)*v),q.dove[2]+.35*u*v); x.an.fermo=&"Idle"; folla.append(x); i+=1
	for w in q.get("figure",[]):
		var x:=Attore.new(); add_child(x); var bi:bool=w[0]=="bimbo"; x.crea(g,("scalzo" if g.ha("zucchetto") else "folletto") if bi else w[0],.52 if bi else 1.0,"-"); if bi: Folletto.misure(x)
		x.metti(Vector3(w[1],0,w[2]),w[3]); x.an.fermo=&"Idle"; x.set_meta("va",w[4]); folla.append(x); if w.size()>5: x.set_meta("poi",w[5]); x.set_meta("t",0.0)
	if q.has("fagotto"): _fagotto(q.fagotto)
func _fagotto(p:Array): # [x,z,altezza] posato, oppure [] in braccio alla prima figura
	fagotto=Node3D.new(); var b:=MeshInstance3D.new(); var c:=CapsuleMesh.new(); c.radius=.11; c.height=.46; c.radial_segments=7; c.rings=2; b.mesh=c; b.rotation=Vector3(0,0,PI/2); var m:=StandardMaterial3D.new(); m.albedo_color=Color(.86,.8,.68); m.roughness=1; b.material_override=m; fagotto.add_child(b)
	var t:=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=.07; s.height=.14; s.radial_segments=7; s.rings=4; t.mesh=s; t.position=Vector3(.16,.07,.03); var n:=StandardMaterial3D.new(); n.albedo_color=Color(.82,.6,.46); n.roughness=1; t.material_override=n; fagotto.add_child(t)
	if p.is_empty(): folla[0].vis.add_child(fagotto); folla[0].set_meta("culla",1)
	else: add_child(fagotto); fagotto.position=Vector3(p[0],g.T.quota(p[0],p[1])+p[2],p[1]); fagotto.rotation.y=.5
# le braccia piegate sotto il fagotto, che segue il petto: gomito, mano e fagotto sono misure dello scheletro a riposo
func _culla(x:Attore):
	var s:=x.sk; var b:=s.find_bone("spine_03"); var M:=s.get_bone_global_pose(b)*s.get_bone_global_rest(b).affine_inverse()
	for q in [["l",Vector3(.27,1.19,.02),Vector3(.06,1.085,.2)],["r",Vector3(-.27,1.19,.02),Vector3(-.07,1.115,.215)]]: _volgi(s,"upperarm_"+q[0],"lowerarm_"+q[0],M*(q[1] as Vector3)); _volgi(s,"lowerarm_"+q[0],"hand_"+q[0],M*(q[2] as Vector3))
	if is_instance_valid(fagotto): fagotto.transform=s.transform*M*Transform3D(Basis(Vector3.BACK,.12),Vector3(0,1.235,.235))
static func _volgi(s:Skeleton3D,osso:String,figlio:String,meta:Vector3): # gira un osso finche' il figlio guarda il punto
	var b:=s.find_bone(osso); var T:=s.get_bone_global_pose(b); var d:=(s.get_bone_global_pose(s.find_bone(figlio)).origin-T.origin).normalized(); var v:=(meta-T.origin).normalized()
	s.set_bone_pose_rotation(b,(s.get_bone_global_pose(s.get_bone_parent(b)).basis.inverse()*Basis(Quaternion(d,v))*T.basis).get_rotation_quaternion())
# l'ultimo quadro: chi se ne andava si ferma e si gira (`gira`, `verso`), e il piccolo gli va incontro (`parte`, `vel`, `ferma`)
func _recita(x:Attore,dt:float):
	var q:Dictionary=x.get_meta("poi"); var t:float=x.get_meta("t")+dt; x.set_meta("t",t)
	if q.has("gira") and t>q.gira: x.set_meta("va",move_toward(x.get_meta("va"),0.0,dt*1.6)); if t>q.gira+.8: x.yaw=lerp_angle(x.yaw,q.verso,1-exp(-dt*3.2))
	if q.has("parte") and t>q.parte:
		var v:Vector3=folla[0].position-x.position; x.yaw=lerp_angle(x.yaw,atan2(v.x,v.z),1-exp(-dt*5)); x.set_meta("va",move_toward(x.get_meta("va"),q.vel if Vector2(v.x,v.z).length()>q.ferma else 0.0,dt*3))
func disegna(dt:float):
	for x in folla: if is_instance_valid(x):
		if x.has_meta("poi"): _recita(x,dt)
		x.p0=x.position; x.sp=x.get_meta("va",0.0)
		if x.sp>0: var o:Vector3=x.position+Vector3(sin(x.yaw),0,cos(x.yaw))*x.sp*dt; x.position=Vector3(o.x,g.T.quota(o.x,o.z),o.z); x.p0=x.position
		x.disegna(dt,dt,1.0)
		if x.has_meta("culla"): _culla(x)
	if svanisce>=0:
		svanisce+=dt; var k:=clampf((svanisce-4.0)/5.0,0,1)
		if k>0: for x in folla: if is_instance_valid(x): for m in x.find_children("*","GeometryInstance3D",true,false): m.transparency=k
	if a==null: return
	a.p0=a.position; a.sp=0; a.vis.visible=g.zona=="sogno"; a.disegna(dt,dt,1.0)
