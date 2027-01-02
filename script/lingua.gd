class_name Lingua
# L'italiano e' la lingua del gioco e sta nel codice e in gioco.json; l'inglese e' un dizionario a parte (dati/inglese.json, frase italiana -> frase inglese).
# Negli script ogni frase che si legge passa da Lingua.t(), prima del `%`. Le voci di gioco.json si cambiano sul posto, cosi' la lingua si sceglie anche a partita aperta.
const LINGUE=[["it","Italiano"],["en","English"]]
static var ora:="it"; static var diz:={}; static var posti:=[] # [contenitore, chiave, frase italiana]
static func t(s:String)->String: return s if ora=="it" else diz.get(s,s)
static func carica(): if diz.is_empty(): diz=JSON.parse_string(FileAccess.get_file_as_string("res://dati/inglese.json"))
static func segna(o): # ricorda dove stanno le frasi di gioco.json
	carica(); var K=o.keys() if o is Dictionary else range(o.size())
	for k in K:
		if o[k] is Dictionary or o[k] is Array: segna(o[k])
		elif o[k] is String and diz.has(o[k]): posti.append([o,k,o[k]]); o[k]=t(o[k])
static func scegli(l:String):
	carica(); ora=l if l=="en" else "it"
	for p in posti: p[0][p[1]]=t(p[2])
static func rifai(s:String)->String: var k=diz.find_key(s); return t(k if k else s)
# un nome dopo «Parla con»: l'articolo va minuscolo
static func con(n:String)->String:
	for a in ["Il ","La ","Lo ","The "]: if n.begins_with(a): return a.to_lower()+n.substr(a.length())
	return n
# la prima volta: quella del sistema. Chi giocava gia' resta in italiano
static func prima(nuova:bool)->String:
	var v:=OS.get_environment("CONTRORA_LINGUA"); if v: return v
	return "it" if not nuova or OS.get_locale_language()=="it" else "en"
