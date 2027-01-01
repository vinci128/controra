extends SceneTree
# senza schermo
# tutto si raggiunge a piedi? (griglia, senza grafica)
func _init():
	var D=Terreno.gioco(); var tot:=0; var no:=0
	for z in ["terra","peschici","segrete","salento","vieste","monte","tremiti","calena","umbra","sogno","uria"]:
		var T:=Terreno.di(z); T.chiusi=0; var L:=[]; var c=D.punti
		for q in D.focare: L.append([q.n,q.x,q.z,2.0])
		for q in D.items: L.append([q[2],q[0],q[1],1.4])
		for q in D.pag: L.append([q.get("n",q.t),q.x,q.z,2.3])
		for q in D.rel: if q.x!=null: L.append([q.id,q.x,q.z,1.6])
		for q in D.casse: L.append(["cassa "+q.id,q.x,q.z,1.5])
		for q in D.lame: L.append([q.id,q.x,q.z,1.6])
		for q in D.gente: L.append([q.id,q.x,q.z,2.2])
		for q in D.segni: L.append([q.id,q.x,q.z,1.6])
		for q in D.gatte: L.append([q.id,q.x,q.z,1.0])
		for q in D.folletto.punti+[[D.folletto.x,D.folletto.z],[D.tesoro.x,D.tesoro.z]]: L.append(["folletto",q[0],q[1],.6])
		for q in D.spawn: L.append([q[0],q[1],q[2],.6])
		for q in [["pes"]+c.pes,["su"]+c.su,["giu"]+c.giu,["uscita"]+c.uscita,["v",34.6,2007.0],["u",0,-77.6],["f",0,266],["o",0,915.4],["m",0,2601.2],["cripte",-9.6,2784]]: L.append(q+[2.1])
		L=L.filter(func(q): return Terreno.zona_di(q[2])==z); var s=.3; var W:=int(T.w*T.p/s); var H:=int(T.h*T.p/s); var vis:=PackedByteArray(); vis.resize(W*H); var st:=PackedInt32Array(); var f0=null
		for q in D.focare: if Terreno.zona_di(q.z)==z: f0=q; break
		if f0==null: f0={x=0.0,z=5166.0} # il sogno non ha focare
		for a in range(-8,9): for b in range(-8,9):
			var x=f0.x+a*.3; var y=f0.z+b*.3
			if T.dist(x,y)>.3: var k:=int((y-T.z0)/s)*W+int((x-T.x0)/s); vis[k]=1; st.append(k)
		while st.size():
			var k:=st[-1]; st.remove_at(st.size()-1); var i:=k%W; var j:=k/W
			for d in [[1,0],[-1,0],[0,1],[0,-1]]:
				var a:int=i+d[0]; var b:int=j+d[1]
				if a<0 or b<0 or a>=W or b>=H or vis[b*W+a]: continue
				var x:float=T.x0+(a+.5)*s; var y:float=T.z0+(b+.5)*s
				if T.dist(x,y)<.05: continue
				var bl:=false
				for q in T.celle.get(Vector2i(int(floor(x/4)),int(floor(y/4))),[]): if Vector2(x-q.x,y-q.y).length()<q.z+.33: bl=true
				if bl or absf(T.quota(x,y)-T.quota(T.x0+(i+.5)*s,T.z0+(j+.5)*s))>.6: continue
				vis[b*W+a]=1; st.append(b*W+a)
		for q in L:
			tot+=1; var n:=int(q[3]/s); var i:=int((q[1]-T.x0)/s); var j:=int((q[2]-T.z0)/s); var okk:=false
			for a in range(-n,n+1): for b in range(-n,n+1): if a*a+b*b<=n*n and i+a>=0 and i+a<W and j+b>=0 and j+b<H and vis[(j+b)*W+i+a]: okk=true
			if not okk: no+=1; print("NON RAGGIUNTO ",z," ",q)
	var vi:=0
	for f in D.focare: for q in D.spawn: if Vector2(f.x-q[1],f.z-q[2]).length()<10: vi+=1; print("TROPPO VICINO ",f.n," ",q)
	print("OK" if vi==0 else "NO"," nessun nemico addosso alle focare")
	print("controllati %d, irraggiungibili %d"%[tot,no]); print("OK" if no==0 else "NO"," tutto raggiungibile"); print("FINE"); quit()
