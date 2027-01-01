extends "base.gd"
# tempo 60
# cancelli che si aprono da una parte sola, lacrime perse in luoghi che non ci sono piu', luci delle zone rifatte
func prova():
	for q in Terreno.gioco().porte:
		if q.has("campane"): continue # lo prova uria.gd
		if q.has("mini") or q.has("boss"): await sbarrata(q); continue
		var v:=Vector2(q.verso[0],q.verso[1]).normalized(); var c:=Vector2(q.x,q.z); var g:=int(q.g); nuova()
		var a:=c+v*1.6; vai(a.x,a.y,atan2(-v.x,-v.y)); solo(null); G.S.items=range(Terreno.gioco().items.size()); G.C.prepara(); await fino(func(): return G.azione_ora!=null,5); ok(q.id+": chiuso",not G.T.dentro(q.x,q.z)); ok("  da fuori non si apre",G.azione_ora!=null and G.azione_ora[0]=="Spingi il cancello",G.azione_ora); G.premi("act"); await aspetta(.2); ok("  resta chiuso",not G.S.porte.has(q.id)); await foto(q.id+"_chiuso")
		var p:Vector3=G.T.muovi(Vector3(a.x,0,a.y),Vector3(-v.x,0,-v.y)*3.5,.35); ok("  e non si passa",(Vector2(p.x,p.z)-c).dot(v)>0,p)
		var b:=c-v*1.6; G.metti(b.x,b.y,atan2(v.x,v.y)); await sec(.3); ok("  da dentro si apre",G.azione_ora!=null and G.azione_ora[0]=="Apri il cancello",G.azione_ora); G.premi("act"); await sec(1.8); ok("  aperto",G.S.porte.has(q.id) and G.T.dentro(q.x,q.z)); await foto(q.id+"_aperto")
		p=G.T.muovi(Vector3(b.x,0,b.y),Vector3(v.x,0,v.y)*3.5,.35); ok("  si passa",(Vector2(p.x,p.z)-c).dot(v)>0,p); G.popola(); ok("  resta aperto dopo il riposo",G.T.dentro(q.x,q.z)); ok("  e nel salvataggio",Salva.partita().porte.has(q.id))
	nuova(); vai(0,112); G.P.inv=999 # il Cavaliere si sveglia solo nella sua piazza
	for q in [[0,112],[11,106],[0,122]]: G.metti(q[0],q[1],0); await sec(.25); ok("fuori dalla piazza il Cavaliere dorme %s"%[q],G.boss==null)
	G.metti(0,131,0); await sec(.3); ok("  nella piazza si sveglia",G.boss!=null and G.boss.tipo=="cavaliere"); G.boss=null
	var s:=Salva.nuova(); s.erase("porte"); ok("partita vecchia: nessun cancello aperto",Salva.aggiusta(s).porte==[])
	ok("il sentiero di fianco alla cattedrale non c'e' piu'",not Terreno.di("terra").dentro(33,150) and not Terreno.di("terra").dentro(18.5,190.2))
	for l in [[33.0,150.0],[12.0,1125.0+200.0],[-19.0,90.0-60.0],[0.0,1135.0]]:
		nuova(); G.S.lost={x=l[0],z=l[1],n=50}; vai(0,l[1] if l[1]<400 else 922.0); G.C.prepara(); ok("lacrime perse in %s"%[l],G.T.dentro(G.S.lost.x,G.S.lost.z),G.S.lost)
	vai(29,-3,PI); solo(null); await sec(1); ok("nel frantoio il lume e' acceso",G.lume.light_energy>.5,G.lume.light_energy); await foto("frantoio"); vai(0,18); solo(null); await sec(1); ok("fuori no",G.lume.light_energy<.1,G.lume.light_energy)
# la porta tenuta da un boss o da un mini boss: chiusa finche' lui e' in piedi, da nessuna parte si passa
func sbarrata(q):
	var v:=Vector2(q.verso[0],q.verso[1]).normalized(); var c:=Vector2(q.x,q.z); var b:=c-v*1.6; nuova(); vai(b.x,b.y,atan2(v.x,v.y)); solo(null); G.S.items=range(Terreno.gioco().items.size()); G.C.prepara(); await fino(func(): return G.azione_ora!=null,5)
	ok(q.id+": sbarrata",not G.T.dentro(q.x,q.z)); ok("  non si apre a mano",G.azione_ora!=null and G.azione_ora[0]=="Spingi il cancello",G.azione_ora); var p:Vector3=G.T.muovi(Vector3(b.x,0,b.y),Vector3(v.x,0,v.y)*3.5,.35); ok("  e non si passa",(Vector2(p.x,p.z)-c).dot(v)<0,p); await foto(q.id+"_chiuso")
	if q.has("boss"): G.S.boss[q.boss]=true; G.T.cancello(int(q.g),false); G.C.apri_boss(q.boss)
	else: G.S.mini.append(q.mini); G.C.apri_mini(q.mini)
	await sec(1.8); ok("  caduto lui si apre",G.T.dentro(q.x,q.z)); await foto(q.id+"_aperto"); G.popola(); ok("  resta aperta dopo il riposo",G.T.dentro(q.x,q.z))
	if q.has("boss"): return
	nuova(); G.S.boss.pizzomunno=true; vai(b.x,b.y); ok("  aperta a chi ha gia' battuto il Pizzomunno",G.T.dentro(q.x,q.z))
