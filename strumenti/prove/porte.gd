extends "base.gd"
# tempo 60
# cancelli che si aprono da una parte sola, lacrime perse in luoghi che non ci sono piu', luci delle zone rifatte
func prova():
	for q in Terreno.gioco().porte:
		var v:=Vector2(q.verso[0],q.verso[1]).normalized(); var c:=Vector2(q.x,q.z); var g:=int(q.g); nuova()
		var a:=c+v*1.6; vai(a.x,a.y,atan2(-v.x,-v.y)); solo(null); G.S.items=range(Terreno.gioco().items.size()); G.C.prepara(); await fino(func(): return G.azione_ora!=null,5); ok(q.id+": chiuso",not G.T.dentro(q.x,q.z)); ok("  da fuori non si apre",G.azione_ora!=null and G.azione_ora[0]=="Spingi il cancello",G.azione_ora); G.premi("act"); await aspetta(.2); ok("  resta chiuso",not G.S.porte.has(q.id)); await foto(q.id+"_chiuso")
		var p:Vector3=G.T.muovi(Vector3(a.x,0,a.y),Vector3(-v.x,0,-v.y)*3.5,.35); ok("  e non si passa",(Vector2(p.x,p.z)-c).dot(v)>0,p)
		var b:=c-v*1.6; G.metti(b.x,b.y,atan2(v.x,v.y)); await sec(.3); ok("  da dentro si apre",G.azione_ora!=null and G.azione_ora[0]=="Apri il cancello",G.azione_ora); G.premi("act"); await sec(1.8); ok("  aperto",G.S.porte.has(q.id) and G.T.dentro(q.x,q.z)); await foto(q.id+"_aperto")
		p=G.T.muovi(Vector3(b.x,0,b.y),Vector3(v.x,0,v.y)*3.5,.35); ok("  si passa",(Vector2(p.x,p.z)-c).dot(v)>0,p); G.popola(); ok("  resta aperto dopo il riposo",G.T.dentro(q.x,q.z)); ok("  e nel salvataggio",Salva.partita().porte.has(q.id))
	var s:=Salva.nuova(); s.erase("porte"); ok("partita vecchia: nessun cancello aperto",Salva.aggiusta(s).porte==[])
	for l in [[12.0,1125.0+200.0],[-19.0,90.0-60.0],[0.0,1135.0]]:
		nuova(); G.S.lost={x=l[0],z=l[1],n=50}; vai(0,l[1] if l[1]<400 else 922.0); G.C.prepara(); ok("lacrime perse in %s"%[l],G.T.dentro(G.S.lost.x,G.S.lost.z),G.S.lost)
	vai(29,-3,PI); solo(null); await sec(1); ok("nel frantoio il lume e' acceso",G.lume.light_energy>.5,G.lume.light_energy); await foto("frantoio"); vai(0,18); solo(null); await sec(1); ok("fuori no",G.lume.light_energy<.1,G.lume.light_energy)
