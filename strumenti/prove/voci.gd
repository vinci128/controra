extends "base.gd"
# tempo 40
# coerenza dei dialoghi: la rete di Mena e Donato, Rocco dopo la sorella, il cambio di Nunziata, e nessuno che aspetta ancora la campana quando ha gia' suonato
func d(id:String)->Dictionary: return Gente.dice(G.C,id)
func testo(id:String)->String: return " ".join(d(id).r)
func prova():
	nuova(); G.S.boss={dama=true}; G.S.npc={mena=2}; ok("Mena parla della rete","una rete" in testo("mena")); d("mena").f.call(); G.S.npc.donato=1; ok("  Donato risponde","Ti manda Mena" in testo("donato")); d("donato").f.call(); ok("  e Mena lo sa","La rivuole" in testo("mena") and "La rivuole" in testo("mena2")); d("mena2").f.call(); ok("  una volta sola",not "La rivuole" in testo("mena") and G.S.npc.rete==3)
	G.S.npc={}; G.S.robe=[]; G.S.rel=["tamburello"]; d("rocco").f.call(); ok("Rocco col tamburello",G.S.npc.rocco==2); ok("  prima della fine","Quando avrai finito" in testo("rocco")); G.S.boss.tarantata=true; ok("  dopo, parla di lei","ultimo" in testo("rocco")); d("rocco").f.call(); ok("  corona e basta",G.S.npc.rocco==3 and await fino(func(): return G.S.robe.has("corona"),12)); ok("  poi dorme","Adesso dorme" in testo("rocco"))
	G.S.npc={rocco=2}; G.S.robe=["corona"]; ok("  partita vecchia: niente doppio premio",not d("rocco").has("f")); G.S.npc={}; G.S.robe=[]; G.S.rel=[]; d("rocco").f.call(); ok("  senza tamburello",G.S.npc.rocco==3)
	G.S.npc={}; ok("Nunziata riconosce","Il cambio eri tu" in testo("nunziata"))
	G.S.boss={dama=true,pizzomunno=true,tarantata=true,leucasia=true,gargano=true,diomede=true,tauro=true}; G.S.scene.append("campana"); ok("la campana ha suonato",Sogno.suonata(G.S)); G.S.rel=["masciaro","anello","tamburello","corda"]
	for q in Terreno.gioco().gente: for n in [1,2,3,4]:
		G.S.npc={mena=2,fiordaliso=4}; G.S.npc[q.id]=n; var t:=testo(q.id); if "uando suon" in t: ok("  %s (%d) aspetta ancora le due"%[q.id,n],false,t)
	ok("  nessuno l'aspetta piu'",true)
