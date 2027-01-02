extends "base.gd"
# tempo 110
# l'inglese: ogni frase di gioco.json e degli script ha la traduzione, i segnaposto coincidono; poi le schermate in inglese, senza italiano rimasto, e il cambio di lingua a partita aperta
const MUTE=["svg","id","i","k","col","cambi","segno","tinta","mus","veste","uso","spawn","stile","fx","scambi","npc","z","tipo"] # voci di gioco.json che non si leggono
const TECNICI=["brigante ","scheda ","veste ","posto ","uso ","dote ","lama ","best ","pag ","bagno ","asp ","lv ","Mouse "," kb"," pad","veste vuoto","posto am%d","asp %s %d"] # chiavi dei riquadri
const SPIE=[" che "," di "," il "," la "," non "," una "," del "," con "," è "," gli "," nel "," si "," della "]
var D:Dictionary; var manca:=[]
func legge(o,v:=""):
	if o is Dictionary: for k in o: if not k in MUTE: legge(o[k],k)
	elif o is Array: for x in o: legge(x,v)
	elif o is String and (" " in o or o!="" and o[0]!=o[0].to_lower()) and not o.begins_with("<") and not D.has(o): manca.append(o.left(60))
func posti(s:String)->Array: var r:=RegEx.create_from_string("%[sd%]|<b>|</b>|NOME"); return r.search_all(s).map(func(m): return m.get_string())
func frasi():
	D=JSON.parse_string(FileAccess.get_file_as_string("res://dati/inglese.json")); legge(JSON.parse_string(FileAccess.get_file_as_string("res://dati/gioco.json"))); ok("gioco.json e' tradotto",manca.is_empty(),manca)
	var st:=[]; var cat:=[]; for k in D: if posti(k)!=posti(D[k]): st.append(k.left(50))
	for k in D: if D.has(D[k]) and D[D[k]]!=D[k]: cat.append(k)
	ok("segnaposto e grassetti",st.is_empty(),st); ok("nessuna traduzione e' anche una frase italiana",cat.is_empty(),cat)
	var nude:=[]; var senza:=[]; var lit:=RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\""); var par:=RegEx.create_from_string("[a-zà-ù]{2}")
	for f in DirAccess.get_files_at("res://script"): if f.ends_with(".gd") and f!="lingua.gd":
		for l in FileAccess.get_file_as_string("res://script/"+f).split("\n"):
			if l.strip_edges().begins_with("#"): continue
			for m in lit.search_all(l):
				var x:=m.get_string(1).c_unescape(); var av:bool=l.substr(0,m.get_start()).ends_with("Lingua.t("); var co:bool=l.strip_edges().begins_with("const ")
				if av and not D.has(x): senza.append(f+": "+x.left(50))
				if av or x in TECNICI or "://" in x or "<svg" in x or "shader_type" in x or " # " in l.substr(0,m.get_start()): continue
				if " " in x and par.search(x) and not (co and D.has(x)) and D.get(x,"")!=x and not x.begins_with("Sop'a spine"): nude.append(f+": "+x.left(50))
	ok("le frasi degli script hanno l'inglese",senza.is_empty(),senza); ok("e passano tutte da Lingua.t",nude.is_empty(),nude)
func italiano(t:String)->bool: # i nomi che restano uguali non contano
	t=t.replace("Torre del Ponte","").replace("il Guercio","")
	for k in D: if D[k]==k: t=t.replace(k,"")
	return SPIE.any(func(s): return s in " "+t.to_lower()+" ")
func testi()->Array:
	var L:=[]; for n in [G.M,G.hud]: for t in n.find_children("*","Label",true,false)+n.find_children("*","RichTextLabel",true,false): if t.is_visible_in_tree() and t.text!="": L.append(t.text)
	return L
func guarda(n:String):
	await sec(.35); var r:=[]; for t in testi(): if D.get(t,t)!=t or italiano(t): r.append(t.left(50))
	ok("in inglese: "+n,r.is_empty(),r); await foto(n)
func prova():
	frasi(); nuova(); var S=G.S; var T:=Terreno.gioco(); ok("si parte in italiano",Lingua.ora=="it" and T.et.contadino.n=="Contadino secco")
	G.titolo(); await libero(); await sec(.4); carta("English"); await fr(3); ok("dal titolo si passa all'inglese",Lingua.ora=="en" and Salva.O.lingua=="en" and T.et.contadino.n=="Withered Farmhand"); await guarda("titolo")
	G.M.apri("crediti"); await guarda("crediti"); G.M.apri("opzioni"); await guarda("opzioni"); G.M.apri("comandi"); await guarda("comandi"); G.M.apri("lama"); await guarda("lama")
	nuova(); S=G.S; S.boss={dama=true}; S.seen[0]=true; S.seen[3]=true; S.tears=5000; S.ferro=9; S.temp.normanna=2; S.bag={frisella=2,pepe=1,sale=1,pietra=1}; S.lame=T.armi.keys(); S.rel=T.rel.map(func(q): return q.id); S.letti=T.pag.filter(func(p): return p.has("id")).map(func(p): return p.id)
	for q in T.vesti: if not S.robe.has(q.id): S.robe.append(q.id)
	for q in T.best: S.best[q.id]=40
	S.eq.am=["santino","lupo",""]; vai(-9,-391.8,PI); solo(null); G.M.apri("pausa"); await guarda("pausa"); G.M.apri("taccuino")
	for s in ["addosso","zaino","aspetto","creature","luoghi"]: G.M._scheda(s); await guarda("taccuino_"+s)
	for i in T.best.size():
		if i==0: G.M._scheda("creature")
		G.M._mostra_chi(T.best[i].id,false); if i%10==0: await guarda("creatura_%d"%i)
	G.M._scheda("addosso"); G.M._apri_posto("am0"); await guarda("amuleti"); G.M.posto=""; G.S.fire=5; G.M.apri("fuoco"); await guarda("focara"); G.M.apri("viaggia"); await guarda("viaggio")
	G.M.chiudi(); G.torna(); vai(-26,-488); await sec(.3)
	var it:=[]
	for b in [{},{dama=true,pizzomunno=true,tarantata=true,leucasia=true,gargano=true,diomede=true,tauro=true}]: for q in T.gente: for n in 5:
		G.S.boss=b.duplicate(); G.S.npc={mena=2}; G.S.npc[q.id]=n; var w=Gente.dice(G.C,q.id)
		if w: for t in w.r+(w.s.call().map(func(x): return x[0]) if w.has("s") else []): if italiano(t): it.append(q.id+": "+t.left(40))
	ok("i dialoghi sono in inglese",it.is_empty(),it); G.S.npc={}
	for i in 4: G.msg(G.consiglio_i(i),3); await guarda("consiglio_%d"%i)
	G.hud.reliquia(T.rel[3]); await guarda("reliquia"); G.M.scena(T.intro,G.titolo); await libero(); await guarda("intro"); G.M._fine_scena(); await libero()
	nuova(); G.S.npc.finale=1; G.S.npc.nome=2; G.M.apri("fine"); await guarda("fine")
	# a partita aperta: chi e' gia' in scena cambia nome, e si torna indietro identici
	nuova(); vai(-26,-488); var e=null; for x in G.E: if e==null: e=x
	var n:String=e.d.n if e else ""; G.lingua("it"); ok("si torna all'italiano",T.et.contadino.n=="Contadino secco" and (e==null or e.d.n!=n),[n,e.d.n if e else ""])
	ok("i dati tornano quelli di prima",Lingua.posti.all(func(p): return p[0][p[1]]==p[2]))
