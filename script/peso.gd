class_name Peso extends Folletto
# Lo scazzamurill sul petto: ogni tanto, dopo un riposo, ci si sveglia con lui seduto addosso e un quarto di fiato in meno. Passa acchiappandolo, o dormendoci sopra alla focara dopo
# npc.petto: 1 quando e' gia' venuto una volta. npc.riposi: riposi (dopo aver combattuto) dall'ultima volta; npc.peso: 1 finche' non lo si prende o si riposa; npc.pettoz: dove e' venuto l'ultima volta, li' non torna. Chi gli ha tenuto lo zucchetto lo vede spesso; chi gliel'ha reso trova regali
var svegliato:=false; var alza:=0.0
static func fol(g)->int: return g.S.npc.get("folletto",0)
static func reso(g)->bool: return fol(g) in [3,5] # gli si e' ridato lo zucchetto
static func viene(g)->bool: # la prima volta capita a tutti, anche a chi gliel'ha reso
	if g.vi or g.zona=="peschici" and (fol(g)<3 or g.S.npc.get("petto",0)==0): return false # finche' ruba in piazza, li' sta; e la prima volta aspetta il posto dopo
	if g.S.npc.get("pettoz",0)==luogo(g): return false # non due volte nello stesso posto
	if (reso(g) and g.S.npc.get("petto",0)>0 or g.S.npc.get("riposi",0)<(3 if fol(g)==4 or g.S.npc.get("petto",0)==0 else 7)): return false
	return posti(g).size()>=4
static func luogo(g)->int: return Terreno.gioco().griglie.keys().find(g.zona)+1
static func regalo(g):
	if not fol(g) in [3,5] or g.S.npc.get("riposi",0)<5: return
	g.S.npc.riposi=0; var k:String=["frisella","sale","pepe"][randi()%3]; g.C.dai(k); g.sfx("pick"); g.msg(Lingua.t("Sotto la testa hai trovato qualcosa: %s. Da lontano, una risatina.")%Terreno.gioco().usi[k].n.to_lower(),6); g.salva()
# attorno alla focara, dove si puo' correre: a pochi passi, mai fra i nemici
static func posti(g)->Array:
	var f:Dictionary=g.F(g.S.fire); var o:=[]
	for r in [4.5,6.5,8.5]:
		for i in 10:
			var a:float=i*TAU/10+r; var x:float=f.x+sin(a)*r; var z:float=f.z+cos(a)*r
			if o.size()<9 and g.T.dist(x,z)>.6 and absf(g.T.quota(x,z)-g.T.quota(f.x,f.z-1.8))<1.6 and _via(g,Vector2(f.x,f.z),Vector2(x,z)) and o.all(func(q): return Vector2(q[0]-x,q[1]-z).length()>2.4): o.append([x,z])
	return o
static func _via(g,o:Vector2,m:Vector2)->bool: # niente muri in mezzo (la focara stessa si gira)
	for i in range(3,12): var q:=o.lerp(m,i/11.0); if g.T.dist(q.x,q.y)<.3: return false
	return true
func siede(c):
	C=c; g=c.g; punti=posti(g); g.S.npc.peso=1; g.S.npc.petto=1; g.S.npc.pettoz=luogo(g); g.S.npc.riposi=0; var P=g.P; corpo("scalzo" if g.ha("zucchetto") else "folletto",P.position,P.yaw+PI); a.an.fermo=&"Sitting_Idle"; passa("petto")
	P.stm=g.fiato(); P.set_st("rest"); P.an.azione([[0.0,&"LayToIdle",0.0],[2.6,&"LayToIdle",.03],[4.1,&"LayToIdle",1.53]],.01); g.salva(); g.msg(Lingua.t("Non riesci a respirare. C'è qualcuno seduto sul tuo petto, e ride."),4)
func regole(dt:float):
	if alza>0:
		alza-=dt
		if alza<=0 and g.P.st=="rest": g.P.libero(.25)
	if a==null: return
	if st!="petto": super(dt); if a and a.dist(g.P)>40: a.queue_free(); a=null
	if a==null or st!="petto": return
	t+=dt
	if t>1.2 and not svegliato: svegliato=true; ride()
	if t>2.4:
		var P=g.P; var y:float=P.yaw+PI/2; var m:=Vector3(P.position.x+sin(y)*1.1,0,P.position.z+cos(y)*1.1); if not g.T.dentro(m.x,m.z): m=Vector3(punti[0][0],0,punti[0][1])
		a.an.fermo=&"Idle"; a.metti(m,y); g.polvere(m,8); alza=1.6; g.msg(Lingua.t("Lo scazzamurill! Acchiappalo, o il peso ti resta addosso fino al prossimo riposo."),6); fuggi()
func velocita()->float: return maxf(3.6,6.4-.45*salti)
func azione(): return [Lingua.t("Acchiappalo"),prendi] if a and st in ["scappa","ride"] and a.dist(g.P)<=2.0 else null
func prendi():
	if prese<1: sguscia(); return
	g.S.npc.peso=0; g.S.npc.riposi=0; g.P.stm=g.fiato(); g.sfx("heal"); g.P.bagliore(Color(.8,1.0,1.2),.8); a.suona("v_folletto",1.35,-3.0); g.salva()
	if reso(g): passa("fermo"); C.chi=a; g.mira=null; g.P.vis.visible=false; dice([Lingua.t("Non ti voglio male. È che qui si sta caldi, e tu il fuoco lo tieni sempre acceso."),Lingua.t("Lo zucchetto me l'hai ridato, e allora non ci vengo più. Magari ti lascio qualcosa sotto la testa.")],{f=passa.bind("via")}); return
	if not g.ha("zucchetto"): g.msg(Lingua.t("Preso. Ti restituisce il respiro, e scappa ridendo."),5); passa("via"); return
	passa("fermo"); C.chi=a; g.mira=null; g.P.vis.visible=false
	dice([Lingua.t("Te l'avevo detto che venivo. Ho freddo in testa, e tu stai caldo."),Lingua.t("Ridammelo, e sul petto non mi ci siedo più.")],{s=func(): return [[Lingua.t("Ridagli lo zucchetto."),rendi],[Lingua.t("Tieniti lo zucchetto."),tieni]]})
func rendi(): g.S.rel.erase("zucchetto"); g.S.npc.folletto=3; super()
func tieni(): passa("via"); dice([Lingua.t("E allora torno. Dormi poco, se ti riesce.")])
func parla(): prendi()
func disegna(dt:float):
	super(dt)
	if a and st=="petto": # seduto sul petto di chi e' sdraiato
		var P=g.P; var T:Transform3D=P.vis.global_transform*P.sk.transform; var p:Vector3=T*P.sk.get_bone_global_pose(P.sk.find_bone("spine_02")).origin; a.vis.global_position=p+Vector3(0,-.13+.02*sin(g.now*3),0); a.vis.rotation.y=P.yaw+PI
