class_name Baborca extends Node3D
# La Baborca, che abita in fondo alla cisterna del castello. Da un racconto di Peschici, detto con parole nostre: conta come ci si comporta, non cosa si risponde.
# npc: cesta 1 in acqua, 2 ripresa; bab_scala 1 legno, 2 oro; bab_scopa un bit per mucchio; bab_letto, bab_testa; baborca 1 conosciuta, 2 andati via male, 3 stella, 4 perdonati
# bab_cielo 1 sta per cantare il gallo, 2 sta per ragliare l'asino; coda 1 la coda in fronte (effetto in Robe.eff, figura in Corpo._coda)
const VASCA=Vector2(-17,-1141); const ORO_=Vector2(-17,-1138.9); const LEGNO_=Vector2(-17,-1143.1); const CESTA=Vector2(-19.1,-1141); const TAVOLO=Vector2(-41.9,-1139.9)
const MUCCHI=[[-44.6,-1139.6],[-42.8,-1142.4],[-47.0,-1144.4]]; const LETTO=Vector2(-48.1,-1140.5); const LEI=Vector3(-44.8,0,-1143.6); const GIU=Vector2(-47.2,-1138.3); const SU=Vector2(-19.6,-1138.4)
const BUCHI=[Vector2(-49,-1148.9),Vector2(-41.2,-1148.9)]
var C; var g; var chi=null; var cesta:Node3D; var cesta2:Node3D; var scale_:=[]; var mu:=[]; var sfatto:Node3D; var fatto:Node3D; var t:=0.0; var versi:=0; var ferma:=false
func p(k:String)->int: return Gente.passi(C,k)
func m(k:String,v:int): C.S().npc[k]=v
func scopata()->bool: return p("bab_scopa")==7
func buona()->bool: return scopata() and p("bab_letto")==1 and p("bab_testa")==1
func chiusa()->bool: return p("baborca")>2 # non c'e' piu' niente da fare
func in_casa()->bool: return g.P.position.x<-35
func crea(cose):
	C=cose; g=C.g
	if p("cesta")==0: cesta=_cesta(CESTA,1.06); cesta.add_child(C.alone(Color(1,.75,.4),.9,2.6))
	else: _scale()
	if p("cesta")==1: cesta2=_cesta(TAVOLO+Vector2(1.0,0),.94)
	_scala(Vector3(-47.2,-10,-1137.5),4.6,p("bab_scala")==2,-.12)
	for i in 3: mu.append(_mucchio(i) if not p("bab_scopa")>>i&1 else null)
	_letto(); _lei()
func _nodo(x:float,z:float,su:=0.0)->Node3D: var n:=Node3D.new(); add_child(n); n.position=Vector3(x,g.T.quota(x,z)+su,z); return n
func _pezzo(n:Node3D,q:Geo,acc:=.1)->MeshInstance3D: var i:=MeshInstance3D.new(); i.mesh=q.mesh(C._mat(acc)); n.add_child(i); return i
func _cesta(v:Vector2,su:float)->Node3D: # di paglia intrecciata, senza manici
	var n:=_nodo(v.x,v.y); n.position.y=(-6.0 if v.x>-35 else -10.0)+su; var q:=Geo.new(false,4); q.varia=.09; var K:=[Geo.col(0xcaa860),Geo.col(0xb08c48)]; var L:=[]
	for i in 7: var u:=i/6.0; var r:=.15+.085*u; L.append([Vector3(0,u*.24,0),Vector3(0,0,r),Vector3(r,0,0),K[i%2]])
	q.tubo(L,14); q.tubo([[Vector3(0,.235,0),Vector3(0,0,.2),Vector3(.2,0,0),Geo.col(0x5a4426)],[Vector3(0,.2,0),Vector3(0,0,.01),Vector3(.01,0,0),Geo.col(0x5a4426)]],14)
	for i in 14: var a:=i*TAU/14; q.sasso(Transform3D(Basis(Vector3.UP,-a).scaled_local(Vector3(.025,.022,.06)),Vector3(cos(a)*.235,.245,sin(a)*.235)),K[i%2],0,.1,i)
	_pezzo(n,q); return n
func _scala(piede:Vector3,h:float,oro:bool,piega:float): # a pioli
	var n:=Node3D.new(); add_child(n); n.position=piede; n.rotation.x=piega; var q:=Geo.new(false,5); q.varia=.03; var k:=Geo.col(0xf0c050) if oro else Geo.col(0x7a5a3c); var k2:=k.darkened(.2)
	for s in [-1,1]: q.tubo([[Vector3(s*.3,0,0),Vector3(.045,0,0),Vector3(0,0,.045),k],[Vector3(s*.3,h,0),Vector3(.04,0,0),Vector3(0,0,.04),k]],6)
	for i in int(h/.34): q.tubo([[Vector3(-.3,.2+i*.34,0),Vector3(0,.028,0),Vector3(0,0,.028),k2],[Vector3(.3,.2+i*.34,0),Vector3(0,.028,0),Vector3(0,0,.028),k2]],5)
	_pezzo(n,q,.9 if oro else .1); scale_.append(n)
func _scale(): # spuntano dall'acqua, una di fronte all'altra
	_scala(Vector3(VASCA.x,-7.2,ORO_.y-1.1),3.4,true,.28); _scala(Vector3(VASCA.x,-7.2,LEGNO_.y+1.1),3.4,false,-.28)
func _mucchio(i:int)->Node3D:
	var n:=_nodo(MUCCHI[i][0],MUCCHI[i][1]); var q:=Geo.new(false,i+2); q.varia=.1; var K:=[0x5a5244,0x47503f,0x6b5d48,0x3c3a34]
	for j in 26: var a:=j*2.4; var r:=.07*sqrt(j)*1.5; q.sasso(Transform3D(Basis.from_euler(Vector3(j,j*2,j)).scaled_local(Vector3(.12,.05,.09)),Vector3(cos(a)*r,.2*(1-r/.6)+.03,sin(a)*r)),Geo.col(K[j%4]),0,.35,j)
	for j in 5: var a:=j*1.3+i; q.tubo([[Vector3(cos(a)*.1,.16,sin(a)*.1),Vector3(.012,0,0),Vector3(0,0,.012),Geo.col(0xd8d2be)],[Vector3(cos(a)*.42,.1,sin(a)*.42),Vector3(.004,0,0),Vector3(0,0,.004),Geo.col(0xd8d2be)]],4) # lische
	_pezzo(n,q); return n
func _letto():
	sfatto=_nodo(-49.6,-1140.55); sfatto.position.y=-9.32; fatto=_nodo(-49.6,-1140.55); fatto.position.y=-9.32; var q:=Geo.new(false,3); q.varia=.05; var B:=Geo.col(0xe4dccb); var R:=Geo.col(0x8a3a34)
	for i in 16: var a:=i*2.4; q.sasso(Transform3D(Basis.from_euler(Vector3(i*.3,i,i*.2)).scaled_local(Vector3(.36,.12,.26)),Vector3(cos(a)*.16*sqrt(i),.1+.05*(i%3),.3+sin(a)*.24*sqrt(i))),[B,R,B.darkened(.15)][i%3],1,.3,i)
	q.sasso(Transform3D(Basis(Vector3.UP,.7).scaled_local(Vector3(.42,.12,.26)),Vector3(.7,-.2,1.3)),B.darkened(.1),1,.15,2); _pezzo(sfatto,q); var f:=Geo.new(false,3); f.varia=.03; var b:=func(x,y,z,l,h,w,k): f.scatola(Transform3D(Basis(),Vector3(x,y,z)),Vector3(l,h,w),k)
	b.call(0,.08,.3,2.14,.16,2.3,R); b.call(0,.17,-.72,2.14,.05,.34,B); b.call(1.07,-.06,.3,.05,.3,2.3,R)
	for s in [-1,1]: f.sasso(Transform3D(Basis().scaled(Vector3(.46,.14,.25)),Vector3(s*.5,.14,-1.2)),B,1,.05,2)
	_pezzo(fatto,f); _rifatto()
func _rifatto(): var v:=p("bab_letto")==1; fatto.visible=v; sfatto.visible=not v
func _lei():
	if chi: C.gen.erase(chi); chi.a.queue_free()
	chi=C.persona({id="baborca",t="baborcat" if p("bab_testa")==1 else "baborca",n=Lingua.t("La Baborca"),x=LEI.x,z=LEI.z,yaw=0.0})
# ---- cosa si puo' fare ----
func d(v:Vector2)->float: return C.d2(v.x,v.y)
func azione():
	if ferma or not g.in_pace(): return null
	if not in_casa():
		if p("cesta")==0: return [Lingua.t("Guarda nella cestarella"),cade] if d(CESTA)<1.7 else null
		if p("cesta")==2 and p("coda")==0 and chiusa(): return null
		if d(ORO_)<1.5: return [Lingua.t("Scendi per la scala d'oro"),scendi.bind(2)]
		if d(LEGNO_)<1.5: return [Lingua.t("Scendi per la scala di legno"),scendi.bind(1)]
		return null
	for i in 3:
		if mu[i] and C.d2(MUCCHI[i][0],MUCCHI[i][1])<1.5: return [Lingua.t("Scopa"),scopa.bind(i)]
	if p("bab_letto")==0 and d(LETTO)<1.5: return [Lingua.t("Rifai il letto"),rifai]
	if p("cesta")==1 and d(TAVOLO)<1.6: return [Lingua.t("Riprendi la cestarella"),riprendi]
	if p("baborca")>0 and p("bab_testa")==0 and scopata() and p("bab_letto")==1 and C.d2(LEI.x,LEI.z)<2.3: return [Lingua.t("Pettina la Baborca"),pettina]
	for i in 2:
		if d(BUCHI[i])<1.1:
			if p("bab_mani")==0: return [Lingua.t("Infila le mani nel buco"),mani.bind(i)]
		if C.d2(BUCHI[i].x,-1151.4)<1.5: return [Lingua.t("Esci dalla cisterna"),esci.bind(i)]
	if d(GIU)<1.2: return [Lingua.t("Risali alla cisterna"),risali]
	return null
func cade(): # la cesta scivola, e dal fondo qualcuno risponde
	ferma=true; m("cesta",1); var tw:=create_tween(); tw.tween_property(cesta,"position",Vector3(VASCA.x-.5,-5.1,VASCA.y),.45).set_ease(Tween.EASE_OUT); tw.tween_property(cesta,"position:y",-6.4,.9).set_ease(Tween.EASE_IN)
	g.poi(.5,func(): g.sfx("dodge",.5,-2); g.X.onda(Vector3(VASCA.x,-5.28,VASCA.y),1.5,Color(.5,.9,1)))
	g.poi(1.6,func(): cesta.visible=false; g.sfx("bell",.4,-8); g.msg(Lingua.t("La cestarella va a fondo. Poi, da sotto l'acqua, una voce di caverna: «È caduta a casa mia. Se la rivuoi, vientela a prendere.»"),8))
	g.poi(3.6,func(): _scale(); cesta2=_cesta(TAVOLO+Vector2(1.0,0),.94); ferma=false; g.sfx("grind",.8,-6); g.salva())
	g.poi(9.5,func(): if not in_casa(): g.msg(Lingua.t("«Scendi per quella d'oro. Si vede subito che sei gente di riguardo.»"),7))
func _porta(x:float,z:float,yaw:float,f:=Callable()): g.mira=null; ferma=true; g.dissolvi(func(): g.metti(x,z,yaw); ferma=false; if f.is_valid(): f.call(); g.salva())
func scendi(s:int):
	if p("bab_scala")==0: m("bab_scala",s)
	m("bab_mani",0); _porta(-46.0,-1140.6,PI-.25,func(): _rimetti_scala(s); g.hud.banner(Lingua.t("Casa della Baborca")); g.sfx("dodge",.5,-4); g.lampi.getta(g.P.mid(),22,Color(.8,1.6,2),1.2,1.4,1.5,.03))
func _rimetti_scala(s:int): # in casa si vede la scala da cui si e' scesi
	for n in scale_.duplicate(): if n.position.x<-35: scale_.erase(n); n.queue_free()
	_scala(Vector3(-47.2,-10,-1137.5),4.6,s==2,-.12)
func risali(): _porta(SU.x,SU.y,-2.2)
func scopa(i:int):
	m("bab_scopa",p("bab_scopa")|1<<i); var n:Node3D=mu[i]; mu[i]=null; var tw:=create_tween(); tw.tween_property(n,"scale",Vector3.ONE*.01,.5).set_ease(Tween.EASE_IN); tw.tween_callback(n.queue_free); g.polvere(n.position,22); g.sfx("swing",.6,-6); g.poi(.25,g.sfx.bind("swing",.7,-6))
	if scopata(): g.msg(Lingua.t("Sotto lo sporco c'era un pavimento di chianche. Ci si vede quasi dentro."),5)
	g.salva()
func rifai(): m("bab_letto",1); _rifatto(); g.sfx("dodge",.8,-6); g.polvere(Vector3(LETTO.x,0,LETTO.y),8); g.msg(Lingua.t("Lenzuola tirate, due cuscini, la coperta rossa. Di alghe, sotto, ce n'era un cesto."),5); g.salva()
func pettina():
	ferma=true; g.dissolvi(func(): m("bab_testa",1); _lei(); ferma=false; g.salva(); g.msg(Lingua.t("Ci vuole un'ora, o quello che è un'ora qui sotto. Alla fine ha un tuppo come si deve, e si guarda allo specchio da tutt'e due le parti."),7))
func riprendi():
	m("cesta",2); cesta2.visible=false; g.sfx("pick"); g.salva()
	g.msg(Lingua.t("«Presa? Brava gente. Sali per la scala di pietra, quella stretta.»") if buona() else Lingua.t("«Presa? E allora buon viaggio. Sali per il marmo, che è più largo: gente come te non si deve sporcare le spalle.»"),7)
func strada_giusta()->int: return 0 if buona() else 1
func mani(i:int):
	if i!=strada_giusta() or p("cesta")!=2: g.msg(Lingua.t("Il buco è vuoto. Dentro tira aria fredda.") if p("cesta")!=2 else Lingua.t("«Non di là»: la voce viene da sotto, e non è una voce con cui si discute."),4); return
	m("bab_mani",1); g.sfx("pick" if i==0 else "hurt",1.0,-3)
	if i==0: C.lacrime(450); g.lampi.getta(g.P.mid(),24,Color(3,2.3,.8),2,.9,-1,.03); g.msg(Lingua.t("Le mani escono piene d'anelli. Ogni pietra è una lacrima d'ulivo: 450."),6)
	else: g.msg(Lingua.t("Qualcosa di molle, e poi l'odore. Galline. Le mani non si puliscono neanche sul mantello."),6)
	g.salva()
func esci(i:int):
	if p("cesta")!=2: g.msg(Lingua.t("La cestarella è rimasta sul tavolo."),4); return
	if i!=strada_giusta(): g.msg(Lingua.t("In cima c'è solo roccia. «Non di là», dice la voce."),4); return
	if chiusa(): _porta(SU.x,SU.y,-2.2); return
	var gallo:=i==0; _porta(SU.x,SU.y,-2.2,func(): m("baborca",maxi(p("baborca"),2)); m("bab_cielo",1 if gallo else 2); t=0; versi=0)
# ---- lei ----
func dice()->Dictionary:
	if p("coda")==1:
		if buona(): return {r=[Lingua.t("Hai finito? Fatti vedere. Uh, e quella come ti è venuta?"),Lingua.t("L'asino raglia per tutti. Ma chi torna a prendere la scopa in mano ha già chinato la testa abbastanza."),Lingua.t("Sta' fermo. ... Ecco. Questa me la tengo io: ci spolvero la piattaia.")],f=perdona}
		return {r=[Lingua.t("Sei tornato, con quella cosa in fronte. Non si tira via: ci hanno provato col sapone."),Lingua.t("La casa è ancora quella che hai lasciato. La scopa è dietro di te.")]}
	if p("baborca")==4: return {r=[Lingua.t("Scendi quando vuoi. Ma pulisciti i piedi.")]}
	if p("baborca")==3: return {r=[Lingua.t("Ti sta bene. Agli altri bisogna dirglielo, che la stella ce l'hanno in fronte. Tu non chiederlo mai a nessuno.")]}
	if p("baborca")==2 and p("cesta")==2 and not buona(): return {r=[Lingua.t("Ancora tu. L'asino l'hai sentito, e hai guardato per terra. Furbo."),Lingua.t("Furbo non è gentile. La scopa sta dove stava.")]}
	if buona(): return {r=[Lingua.t("Guarda qua. Pare casa di una regina, e la regina sono io."),Lingua.t("Riprenditi la cestarella e sali per la scala di pietra, quella stretta. A metà c'è un buco: infilaci le mani, tutt'e due."),Lingua.t("Quando sei fuori senti cantare un gallo. Tu alza la testa.")] if p("cesta")==1 else [Lingua.t("Sali per la scala di pietra, quella stretta. A metà c'è un buco: infilaci le mani, tutt'e due."),Lingua.t("Quando sei fuori senti cantare un gallo. Tu alza la testa.")]}
	if p("cesta")==2: return {r=[Lingua.t("La cestarella ce l'hai. Sali per la scala di marmo, che è larga. A metà c'è un buco largo pure lui: infilaci le mani."),Lingua.t("Quando sei fuori senti ragliare un asino. Alza la testa, e buon pro ti faccia.")]}
	if p("baborca")==0:
		var f:=func(): m("baborca",1)
		if p("bab_scala")==2: return {r=[Lingua.t("Per la scala d'oro. E certo. Un signore, in casa mia, e io in queste condizioni."),Lingua.t("La cestarella è lì, sul tavolo. Ti chiederei una mano con la casa, ma a un signore non si chiede niente. Vedi tu.")],f=f}
		return {r=[Lingua.t("Per la scala di legno. Quella d'oro non ti piaceva?"),Lingua.t("La cestarella è lì, sul tavolo. Io non dormo da quando gli altri dormono: qualcuno deve pur tenere l'acqua ferma. E la casa, guardala."),Lingua.t("Se hai due braccia: scopa, rifammi il letto, e poi vieni a pettinarmi.")],f=f}
	if scopata() and p("bab_letto")==1: return {r=[Lingua.t("E adesso la testa. Piano, che ci abita gente.")]}
	return {r=[Lingua.t("Il letto, ancora.") if scopata() else Lingua.t("Per terra, ancora. Gli angoli li vedo anche da qui.")]}
func perdona(): m("coda",0); m("baborca",4); g.P.vesti(); g.sfx("heal"); C.lacrime(500); g.salva()
# ---- il gallo e l'asino ----
func disegna(dt:float):
	if cesta and p("cesta")==0: cesta.rotation.y=sin(g.now*.8)*.06
	if p("bab_cielo")==0 or g.modo!="gioco" or g.passo_f!=null or g.zona!="segrete" or in_casa(): return
	t-=dt; var gallo:=p("bab_cielo")==1
	if t<=0:
		t=6.5; versi+=1
		if not gallo and versi>4: m("bab_cielo",0); g.msg(Lingua.t("L'asino si stanca. Hai tenuto gli occhi a terra, e non è successo niente. Stavolta."),6); g.salva(); return
		if versi>1: g.sfx("v_gallo" if gallo else "v_asino",1,-2); g.msg(Lingua.t("Sopra la volta canta un gallo.") if gallo else Lingua.t("Sopra la volta raglia un asino."),4)
		else: t=1.6
	elif versi>1 and g.mira==null and g.cp<-.2: m("bab_cielo",0); _dal_cielo(gallo)
func _dal_cielo(gallo:bool):
	if gallo: m("baborca",3); g.lampi.getta(g.P.mid(1.9),40,Color(3,2.6,1.4),2.2,1.2,-1,.035); g.sfx("perfect"); g.P.bagliore(Color(1.2,1,.5),1.2); g.poi(1.0,Gente.g_amuleto.bind(C,"stella"))
	else: m("coda",1); g.P.vesti(); g.polvere(g.P.position,14); g.sfx("hurt",.8); g.scuoti(.4); g.msg(Lingua.t("Qualcosa ti cade in fronte, e ci resta. È una coda d'asino. Finché la porti, le lacrime che raccogli sono un quinto di meno."),9)
	g.salva()
