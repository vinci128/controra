extends "base.gd"
# tempo 100
# ogni luogo e ogni boss ha il suo brano, il secondo strato entra col combattimento e i due strati non si sfasano
func suona()->Array: return G.mus.keys().filter(func(n): return G.mus[n].playing and G.mus[n].volume_db>-30)
func strato(n:String)->float: return G.mus[n].stream.get_sync_stream_volume(1)
func vuoto(): G.X.pulisci(); solo(null)
func prova():
	await fino(func(): return suona()==["titolo"],8); ok("titolo",suona()==["titolo"],suona()); var pari:=true; var giri:=true
	for n in G.MUSICHE:
		var s=G.mus[n].stream; if s==null: ok("manca "+n,false); continue
		if s is AudioStreamSynchronized: pari=pari and absf(s.get_sync_stream(0).get_length()-s.get_sync_stream(1).get_length())<.001; giri=giri and s.get_sync_stream(0).loop and s.get_sync_stream(1).loop
		else: giri=giri and s.loop and n in ["titolo","finale"]
	ok("strati lunghi uguali",pari); ok("tutti ricominciano",giri); nuova()
	for q in [["peschici",0,-560],["segrete",0,-900],["terra",0,58],["salento",0,1010],["vieste",50,2005],["monte",2,2610],["grotta",6,2778],["tremiti",0,3006],["calena",0,3640],["umbra",0,4212],["sogno",0,5166],["uria",0,5410]]:
		vai(q[1],q[2]); vuoto(); await sec(2.6); ok(q[0],suona()==[q[0]] and G.forza==0,[suona(),G.zona,G.forza])
	# un nemico che insegue porta il tamburo, morto lui se ne va
	vai(2,2610); vuoto(); await sec(.6); var a:=strato("monte"); var e:=Nemico.new(); G.add_child(e); e.nasci(G,"pellegrino",Vector3(2,0,2618),PI,false,99); G.E.append(e); e.ai="chase"; e.cd=99; G.P.inv=99; await sec(1.8); ok("il tamburo entra",a<-20 and strato("monte")>-1,[a,strato("monte")])
	G.P.inv=99; vuoto(); await sec(3); ok("  poi si allontana",strato("monte")<-4,strato("monte"))
	# i boss: brano col loro nome, secondo strato quando si accendono
	for v in G.VARCO:
		var t:=str(v)
		if t=="tarantata": continue
		G.brano=t; await sec(1.6); ok("boss "+t,suona()==[t],suona())
	G.brano="tarantata"; await sec(1.6); ok("boss tarantata",suona()==["tarantata"],suona()); G.brano="tarantata2"; await sec(1.6); ok("  si rialza",suona()==["tarantata2"],suona())
	vai(6,2778); vuoto(); var b:=Nemico.new(); G.add_child(b); b.nasci(G,"gargano",Vector3(6,0,2789),PI,false,99); G.E.append(b); G.boss=b; G.brano="gargano"; b.cd=99; G.P.inv=99; await sec(1); var c:=strato("gargano"); b.lit=true; await sec(1.8); ok("a meta' vita la musica cresce",c<-20 and strato("gargano")>-1,[c,strato("gargano")])
	# nelle scene i quadri cambiano luogo, la musica no
	var D:=Terreno.gioco(); G.boss=null; G.brano=""; vuoto()
	for q in [["intro",D.intro,"titolo"],["risveglio",D.scene.risveglio,"finale"],["otranto",D.scene.otranto,"salento"]]:
		G.M.scena(q[1],G.titolo); await sec(2.4); var bene:=true; var n:=0
		while G.modo=="scena" and n<9: n+=1; bene=bene and suona()==[q[2]]; G.M._avanti(); await sec(1.1)
		ok("scena %s: un brano solo"%q[0],bene and n==q[1].size(),[n,suona()]); await libero(); nuova()
	vai(0,2610)
	G.boss=null; vuoto(); G.morte(); await sec(3); ok("alla morte tace",suona()==[],suona())
