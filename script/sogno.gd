class_name Sogno extends Node3D
# Il finale. A Leuca suonano le due e non si sveglia nessuno: la controra la tiene ferma lo scazzamurill, seduto sul petto di tutti. Si dorme sulla sedia di Mena, lo si trova nella piazza sospesa e si gioca.
# npc.sogno: 1 ci si e' addormentati, 2 gli si e' parlato. npc.finale: 1 ha avuto un nome, 2 si e' rimasti a giocare. npc.nome: quale
const NOME="Lo scazzamurill"; const NOMI=["Elia","Michele","Nicola"]; const C0:=Vector2(0,5200); const SEDIA:=Vector2(-29.2,-490.6)
var g; var a:Attore; var cuoio:Node3D
static func nome(S)->String: return NOMI[clampi(int(S.npc.get("nome",1))-1,0,2)]
static func suonata(S)->bool: return S.boss.get("leucasia",false) and S.scene.has("campana")
# ---- dalla sedia di Mena ----
func dormi():
	g.C.saluta(); g.S.npc.sogno=maxi(1,g.S.npc.get("sogno",0)); g.S.seen[5]=true; g.S.fire=5
	g.scena("sogno",entra) if not g.S.scene.has("sogno") else g.dissolvi(func(): entra())
func entra(): g.entra("sogno"); g.popola(); g.metti(0,5166,0); g.P.riempi(); g.torna(); g.P.set_st("move"); g.hud.banner("La controra",3.4); g.sfx("bell",.62,-4); g.salva()
# ---- chi comanda qui ----
func incontro(): # la prima volta parla, poi si comincia subito
	var b=null; for e in g.E: if e.tipo=="scazzamurill": b=e
	if b==null: return
	if g.S.npc.get("sogno",0)>1: g.inizia_boss("scazzamurill"); return
	g.S.npc.sogno=2; g.C.chi=b; g.mira=null; b.verso_suo(1.1,-3); var f:int=g.S.npc.get("folletto",0)
	g.M.dialogo({n=NOME,r=["Sei tu! Quello che mi ha ridato lo zucchetto. Lo sapevo che tornavi a giocare." if f in [3,5] else "Sei tu. Quello col mio zucchetto in tasca. Fa niente: qui freddo non fa." if f==4 else "Ti sei addormentato! Era ora. Ti guardavo da quando hai acceso il primo fuoco.",
		"La campana l'ho sentita pure io, una e due. Ma le campane svegliano chi dorme da solo. Questi li tengo giù io, seduto sul petto. Tutti quanti, da Peschici a Leuca.",
		"Alla sirena gliel'ho detto io di tenersi il batacchio. Alle due si svegliano, si alzano, e di me non si ricorda nessuno. Basta che le due non arrivano mai.",
		"Te ti ho lasciato sveglio apposta. Giocare da soli non è giocare. Le regole sono facili: chi si stanca, perde."],f=func(): g.poi(.1,g.inizia_boss.bind("scazzamurill"))})
func fase2(e): e.cresci(1); e.d.scarta=0.0; g.msg("«Adesso mi siedo io!» Non riesci a riempire il petto: il fiato si accorcia.",5); e.suona("v_folletto",.6,2)
func fase3(e): e.cresci(2); g.msg("«Allora li chiamo tutti!» Dai bordi della piazza arrivano i sogni degli altri.",5); e.suona("v_folletto",.85,2); g.X.giro=0
# ---- dopo: non si e' mai stancato nessuno, con lui ----
func scelta(): # anche rientrando nella partita: il posto e' sempre questo
	g.dissolvi(func(): g.entra("sogno"); g.popola(); g.metti(0,5197.4,0); g.P.riempi(); g.torna(); g.P.set_st("move"); g.poi(1.4,parla))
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
	g.M.dialogo({n=NOME,r=["Aspetta. Aspetta che ho il fiatone. Con me non si era mai stancato nessuno: smettevano prima, e andavano a tavola.",
		"Adesso ti svegli anche tu, e io torno dietro la porta. Non so nemmeno come si chiama, dove sto. Chi non ha il nome, non ha neanche l'indirizzo."],
		s=func(): return [["Ti do un nome.",quale],["Resto a giocare.",resta]]})
func quale(): g.M.dialogo({n=NOME,r=["Un nome? Mio? E che nome?"],s=func(): return [["Elia, come il santo di Peschici.",battezza.bind(1)],["Michele, come l'Arcangelo.",battezza.bind(2)],["Nicola, che è di tutti.",battezza.bind(3)]]})
func battezza(i:int):
	g.S.npc.nome=i; g.S.npc.finale=1; var n:String=NOMI[i-1]; g.salva()
	g.M.dialogo({n=n,r=["%s."%n,"%s. %s. Allora se dalla finestra chiamano %s, quello sono io."%[n,n,n],"Fammi l'acqua in testa, prima che si svegliano. Però piano, che è fredda."],f=func(): g.poi(.1,chiudi)})
func resta():
	g.S.npc.finale=2; g.salva()
	g.M.dialogo({n=NOME,r=["Davvero? ... Davvero davvero?","Allora conto io. Tu nasconditi. Il pomeriggio è lungo, l'ho fatto lungo apposta."],f=func(): g.poi(.1,chiudi)})
func chiudi():
	var buono:bool=g.S.npc.get("finale",0)==1; var L:Array=Terreno.gioco().scene["risveglio" if buono else "resta"].duplicate(true); var n:=nome(g.S)
	for q in L: q.t=q.t.replace("NOME",n)
	g.S.scene.append("risveglio" if buono else "resta"); g.mira=null; g.M.scena(L,g.fine)
func disegna(dt:float):
	if a==null: return
	a.p0=a.position; a.sp=0; a.vis.visible=g.zona=="sogno"; a.disegna(dt,dt,1.0)
