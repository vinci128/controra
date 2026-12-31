class_name Robe
# Vesti, mantelli, amuleti e tempra delle lame. I dati stanno in `vesti` ed `effetti` di gioco.json
const POSTI=[["testa","Testa"],["busto","Vesti"],["manto","Mantello"]]
const TEMPRA=[[1,250],[1,500],[2,900],[2,1500],[3,2400]] # ferro battuto e lacrime per ogni tempra
static var ind:={}; static var somme:={}; static var per:=""
static func di(id:String)->Dictionary:
	if ind.is_empty(): for q in Terreno.gioco().vesti: ind[q.id]=q
	return ind.get(id,{})
static func addosso(S)->Array: return [S.eq.testa,S.eq.busto,S.eq.manto]+S.eq.am.slice(0,posti(S))
static func eff(S,k:String)->float: # somma tenuta da parte finche' non cambia qualcosa
	if S==null: return 0.0
	var A:=addosso(S); var c:="|".join(PackedStringArray(A))
	if c!=per:
		per=c; somme={}
		for id in A: for e in di(id).get("eff",{}): somme[e]=somme.get(e,0.0)+di(id).eff[e]
	return somme.get(k,0.0)
static func posti(S)->int: var n:int=S.boss.values().count(true); return 3 if n>3 or S.ng>0 else 2 if n>0 else 1 # quanti amuleti si portano
static func tempra(S)->float: return 1+.08*S.temp.get(S.w,0)
static func mie(S,s:String)->Array: return Terreno.gioco().vesti.filter(func(q): return q.s==s and S.robe.has(q.id))
static func metti(S,s:String,id:String,i:=0):
	if s!="am": S.eq[s]=id; return
	for j in 3: if S.eq.am[j]==id: S.eq.am[j]="" # uno stesso amuleto sta in un posto solo
	S.eq.am[i]=id
# "+8% Danno", e se e' un bene
static func voci(id:String)->Array:
	var E:Dictionary=Terreno.gioco().effetti; var L:=[]; var f:Dictionary=di(id).get("eff",{})
	for k in f: L.append(["%s %s%d%s"%[E[k][0],"+" if f[k]>0 else "−",absi(int(f[k])),E[k][1]],f[k]*E[k][2]>0])
	return L
static func dillo(id:String)->String: var L:=voci(id); return ", ".join(L.map(func(q): return q[0])) if L else "Nessun effetto."
