extends SceneTree
# senza schermo
# cammina davvero (Terreno.muovi, passo di gioco) dalla focara d'inizio a ogni focara e passaggio della zona
func _init():
	var D=Terreno.gioco(); var c=D.punti; var tot:=0; var no:=0
	for z in {"terra":0,"peschici":4,"segrete":-1,"salento":9,"vieste":11,"monte":13,"tremiti":17,"calena":20,"umbra":21,"uria":24}:
		var T:=Terreno.di(z); T.chiusi=0; var F=D.focare[{"terra":0,"peschici":4,"segrete":6,"salento":9,"vieste":11,"monte":13,"tremiti":17,"calena":20,"umbra":21,"uria":24}[z]]; var s:=.3; var W:=int(T.w*T.p/s); var H:=int(T.h*T.p/s); var pre:=PackedInt32Array(); pre.resize(W*H); pre.fill(-1); var st:=PackedInt32Array(); var p0:=Vector3.ZERO
		for a in range(-8,9): for b in range(-8,9):
			var x=F.x+a*.3; var y=F.z+b*.3
			if T.dist(x,y)>.4 and st.is_empty(): var k:=int((y-T.z0)/s)*W+int((x-T.x0)/s); pre[k]=k; st.append(k); p0=Vector3(x,0,y)
		var h:=0
		while h<st.size():
			var k:=st[h]; h+=1; var i:=k%W; var j:=k/W
			for d in [[1,0],[-1,0],[0,1],[0,-1]]:
				var a:int=i+d[0]; var b:int=j+d[1]
				if a<0 or b<0 or a>=W or b>=H or pre[b*W+a]>=0: continue
				var x:float=T.x0+(a+.5)*s; var y:float=T.z0+(b+.5)*s; var bl:=T.dist(x,y)<.2
				for q in T.celle.get(Vector2i(int(floor(x/4)),int(floor(y/4))),[]): if Vector2(x-q.x,y-q.y).length()<q.z+.42: bl=true
				if not bl: pre[b*W+a]=k; st.append(b*W+a)
		var L:=[]
		for q in D.focare: L.append([q.n,q.x,q.z])
		for q in [["discesa"]+c.pes,["su"]+c.su,["giu"]+c.giu,["uscita"]+c.uscita,["verso Calena",34.6,2007.0],["verso il monte",0,-77.6],["fine scogliera",0,266],["verso scogliera",0,915.4],["giu' dal monte",0,2601.2],["barca",33.6,-618.6],["barca indietro",0,3000.9],["barca a Vieste",13.2,2239],["barca per Vieste",-6.4,3000.9],["cripte",-9.6,2784],["altare",6,2795.6],["cripta",0,3611],["Calena, verso Vieste",-4,3789.2],["foresta, inizio",0,4201.4],["foresta, monte",0,4409],["tratturo",-54,4301.8],["tratturo di Calena",47,3779.6]]: L.append(q)
		for q in L:
			if Terreno.zona_di(q[2])!=z: continue
			tot+=1; var best:=-1; var bd:=2.2
			for k in st: var dd:=Vector2(T.x0+(k%W+.5)*s-q[1],T.z0+(k/W+.5)*s-q[2]).length(); if dd<bd: bd=dd; best=k
			if best<0: no+=1; print("NO ",z," ",q); continue
			var via:=[]; var k:=best
			while pre[k]!=k: via.append(Vector3(T.x0+(k%W+.5)*s,0,T.z0+(k/W+.5)*s)); k=pre[k]
			via.reverse(); var p:=p0; var passi:=0; var i:=0; var sal:=0.0; var y0:=T.quota(p.x,p.z)
			while i<via.size() and passi<via.size()*40+600:
				passi+=1; var m:Vector3=via[i]-p; m.y=0
				if m.length()<.25: i+=1; continue
				p=T.muovi(p,m.normalized()*3.9/120,.35); var y1:=T.quota(p.x,p.z); sal=maxf(sal,absf(y1-y0)); y0=y1
			if i<via.size(): no+=1; print("FERMO ",z," ",q," a ",p)
			elif sal>.45: print("  gradino %.2f verso %s"%[sal,q[0]])
	print("percorsi %d, falliti %d"%[tot,no]); print("OK" if no==0 else "NO"," tutti i percorsi"); print("FINE"); quit()
