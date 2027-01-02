class_name Salva
# Partita, opzioni e comandi. I file stanno nella cartella dati del gioco (CONTRORA_DATI per le prove)
static var O:={q=2,scala=1.0,vol=.7,mus=1.0,eff=1.0,testo=1.0,campo=62.0,trem=1.0,avvisi=true,sens=1.0,invY=false,vib=true,fps=false,pieno=true,lingua="",kb={},pad={}}
static func cartella()->String:
	var e:=OS.get_environment("CONTRORA_DATI"); return e if e else "user://"
static func file(n:String)->String: return cartella().path_join(n)
static func leggi(n:String):
	if not FileAccess.file_exists(file(n)): return null
	return JSON.parse_string(FileAccess.get_file_as_string(file(n)))
static func scrivi(n:String,d):
	# prima un file a parte, poi lo scambio: se la corrente salta resta intero quello vecchio
	var f:=FileAccess.open(file(n+".tmp"),FileAccess.WRITE)
	if f==null: return
	f.store_string(JSON.stringify(d)); f.close()
	if n=="partita.json" and buona(n): DirAccess.copy_absolute(file(n),file(n+".bak"))
	DirAccess.rename_absolute(file(n+".tmp"),file(n))
static func nuova()->Dictionary:
	return {w="normanna",lv={v=0,r=0,f=0,t=0,i=0},tears=0,fire=4,seen=range(Terreno.gioco().focare.size()).map(func(i): return i==4),boss={},items=[],oil=3,deaths=0,time=0.0,ng=0,lost=null,letti=[],rel=[],npc={},bag={},w2="",scene=[],tip={},lame=["normanna","saracena","murgia"],porte=[],
		robe=["cappellaccio","giubba","rosso","nessuno"],eq={testa="cappellaccio",busto="giubba",manto="rosso",am=["","",""]},asp={corpo=0,pelle=2,chioma=0,cap=0,barba=1,tinta=0},temp={},bagni={},ferro=0,casse=[],best={},mini=[],diario={}}
# la lama a tracolla: quella scelta prima di questa, o la prima che si possiede
static func seconda(s:Dictionary):
	if s.w2==s.w or not s.lame.has(s.w2): var l:Array=s.lame.filter(func(k): return k!=s.w); s.w2=l[0] if l else ""
static func buona(n:String)->bool: var s=leggi(n); return s is Dictionary and s.has("lv")
# se la partita e' rovinata si usa il salvataggio prima
static func partita(n:="partita.json"):
	for k in [n,n+".bak"]:
		if buona(k): return aggiusta(leggi(k))
	return null
# la partita che sta per essere sostituita resta da parte; quelle di pochi secondi non scacciano la copia
const PRIMA="partita-precedente.json"
static func metti_da_parte():
	var s=partita()
	if s and s.time>60: scrivi(PRIMA,s)
static func scambia():
	var a=partita(); var b=partita(PRIMA)
	if b==null: return
	if a: scrivi(PRIMA,a)
	scrivi("partita.json",b)
# numeri interi dopo il JSON, campi nati dopo, partite portate dalla versione in Three.js
static func aggiusta(s:Dictionary)->Dictionary:
	var n:=nuova()
	for k in n:
		if not s.has(k): s[k]=n[k]
	for k in ["tears","fire","oil","deaths","ng","ferro"]: s[k]=int(s[k])
	for q in ["lv","eq","asp"]: s[q].merge(n[q]) # voci nate dopo
	for b in s.boss: if s.boss[b] and not s.best.has(b): s.best[b]=1
	for q in ["lv","asp","temp","best"]: for k in s[q]: s[q][k]=int(s[q][k])
	for k in s.npc: s.npc[k]=int(s.npc[k])
	for k in s.bag: s.bag[k]=int(s.bag[k])
	s.items=s.items.map(func(i): return int(i))
	for b in Gioco.REL_BOSS: # fino alla 2.0.0 uscendo subito dopo un boss il premio andava perso
		if s.boss.get(b,false) and not s.rel.has(Gioco.REL_BOSS[b]): s.rel.append(Gioco.REL_BOSS[b])
	if s.boss.get("tarantata",false) and not s.lame.has("falce"): s.lame.append("falce")
	if s.boss.get("diomede",false) and not s.lame.has("lancia"): s.lame.append("lancia"); s.ferro+=3 # premi nati con la 3.2
	if s.boss.get("tarantata",false) and not s.robe.has("taranta"): s.robe.append("taranta") # premi nati con la 3.0
	if s.npc.get("puparo",0)>1 and not s.robe.has("corazza"): s.robe.append("corazza")
	if s.npc.get("rocco",0)>2 and s.boss.get("tarantata",false) and not s.robe.has("corona"): s.robe.append("corona")
	seconda(s)
	while s.seen.size()<Terreno.gioco().focare.size(): s.seen.append(false)
	return s
static func opzioni():
	if OS.has_feature("mobile"): O.q=0; O.scala=.85; O.fps=true; O.testo=1.25 # per un telefono si parte leggeri: 720 righe ingrandite
	var o=leggi("opzioni.json")
	if o is Dictionary: O.merge(o,true); O.q=int(O.q); _tasti_vecchi()
	if O.lingua=="": O.lingua=Lingua.prima(not o is Dictionary and partita()==null)
	Lingua.scegli(O.lingua)
# fino alla 3.0 la croce affilava e sfogliava lo zaino: chi aveva cambiato i tasti si tiene i suoi, le azioni nuove prendono quelli liberati
static func _tasti_vecchi():
	for d in ["kb","pad"]:
		var m:Dictionary=O[d]; if not m.has("uso"): continue
		for q in [["pepe","grind"],["pietra","uso"],["sale","scegli"],["cambio","cambia"]] if d=="pad" else [["cambio","scegli"],["pepe","grind"],["pietra","uso"]]: m[q[0]]=m.get(q[1],(DKB if d=="kb" else DPAD)[q[0]])
		if d=="pad": m.erase("cambia")
		elif not m.has("sale"): for c in ["K2","K4","K5","K6"]: if not m.values().has(c): m.sale=c; break
		for k in ["grind","uso","scegli"]: m.erase(k)
static func tieni_opzioni(): scrivi("opzioni.json",O)
# ---- comandi ----
const AZ=[["su","In avanti"],["giu","Indietro"],["sx","Sinistra"],["dx","Destra"],["light","Colpo"],["heavy","Forte (tieni per caricare)"],["guard","Guardia"],["lancio","Strummolo (tieni per avvolgere)"],["dodge","Schiva (tieni per correre)"],["art","Arte"],["heal","Olio, e poi friselle"],["lock","Mira"],["cambia","Cambia bersaglio"],["cambio","Cambia lama"],["pepe","Peperoncino"],["sale","Sale grosso"],["pietra","Pietra della grotta"],["act","Interagisci"],["diario","Zaino e taccuino"]]
const DKB={su="KW",giu="KS",sx="KA",dx="KD",light="M1",heavy="M2",guard="KShift",dodge="KSpace",art="KF",heal="KR",lock="KQ",cambia="KTab",act="KE",diario="KT",cambio="KX",pepe="K1",sale="K2",pietra="K3",lancio="KV"}
const DPAD={light="B10",heavy="A5",guard="B9",dodge="B1",art="B3",heal="B2",lock="B8",act="B0",diario="B4",cambio="B14",pepe="B11",sale="B13",pietra="B12",lancio="A4"} # cambia bersaglio: la levetta destra
static func tasti(d:String)->Dictionary:
	var m:Dictionary=(DKB if d=="kb" else DPAD).duplicate(); m.merge(O[d],true)
	if O[d] and not O[d].has("lancio"): # azione nata nella 2.8: non ruba un tasto gia' scelto
		for c in [m.lancio]+(["KV","KB","KH","KZ"] if d=="kb" else ["A4","B7","A5","B9"]): if not O[d].values().has(c): m.lancio=c; break
	return m
static func evento(c:String)->InputEvent:
	var v:=c.substr(1)
	match c[0]:
		"K": var e:=InputEventKey.new(); e.physical_keycode=OS.find_keycode_from_string(v); e.device=-1; return e
		"M": var e:=InputEventMouseButton.new(); e.button_index=int(v); e.device=-1; return e
		"A": var e:=InputEventJoypadMotion.new(); e.axis=int(v); e.axis_value=1; e.device=-1; return e
	var e:=InputEventJoypadButton.new(); e.button_index=int(v); e.device=-1; return e
static func codice(e:InputEvent)->String:
	if e is InputEventKey and e.pressed: return "K"+OS.get_keycode_string(e.physical_keycode)
	if e is InputEventMouseButton and e.pressed and e.button_index<4 or e is InputEventMouseButton and e.pressed and e.button_index>7: return "M%d"%e.button_index
	if e is InputEventJoypadButton and e.pressed: return "B%d"%e.button_index
	if e is InputEventJoypadMotion and e.axis>3 and e.axis_value>.6: return "A%d"%e.axis
	return ""
static func applica_tasti():
	var K:=tasti("kb"); var P:=tasti("pad")
	for q in AZ:
		var a:String=q[0]
		if InputMap.has_action(a): InputMap.erase_action(a)
		InputMap.add_action(a,.4); InputMap.action_add_event(a,evento(K[a]))
		if P.has(a): InputMap.action_add_event(a,evento(P[a]))
	for u in [["ui_accept","B0"],["ui_cancel","B1"]]: # menu: A conferma, B torna, da qualunque controller
		var c:=evento(u[1])
		if not InputMap.action_has_event(u[0],c): InputMap.action_add_event(u[0],c)
	if not InputMap.has_action("pausa"): InputMap.add_action("pausa",.4); InputMap.action_add_event("pausa",evento("KEscape")); InputMap.action_add_event("pausa",evento("B6"))
# assegna un tasto; se era di un'altra azione, le due si scambiano
static func assegna(a:String,d:String,c:String):
	var m:=tasti(d); var prima:String=m[a]
	for k in m:
		if m[k]==c: m[k]=prima
	m[a]=c; O[d]=m; tieni_opzioni(); applica_tasti()
const KN={"Shift":"Maiusc","Space":"Spazio","Tab":"Tab","Enter":"Invio","Up":"Freccia su","Down":"Freccia giù","Left":"Freccia sinistra","Right":"Freccia destra","Ctrl":"Ctrl","Alt":"Alt"}
const PX=["A","B","X","Y","View","Home","Menu","L3","R3","LB","RB","Croce su","Croce giù","Croce sinistra","Croce destra"]
const PP=["Croce","Cerchio","Quadrato","Triangolo","Create","Home","Options","L3","R3","L1","R1","Freccia su","Freccia giù","Freccia sinistra","Freccia destra"]
static func nome(c:String)->String:
	var v:=c.substr(1); var ps:=false
	for j in Input.get_connected_joypads(): ps=ps or Input.get_joy_name(j).to_lower().contains("dual") or Input.get_joy_name(j).to_lower().contains("ps")
	match c[0]:
		"K":
			if KN.has(v): return Lingua.t(KN[v])
			var k:=DisplayServer.keyboard_get_keycode_from_physical(OS.find_keycode_from_string(v)); return OS.get_keycode_string(k) if k else v
		"M": return ["",Lingua.t("Clic sinistro"),Lingua.t("Clic destro"),Lingua.t("Clic centrale")][int(v)] if int(v)<4 else "Mouse "+v
		"A": return ("L2" if ps else "LT") if v=="4" else ("R2" if ps else "RT")
	var i:=int(v); return Lingua.t((PP if ps else PX)[i]) if i<15 else Lingua.t("Tasto ")+v
