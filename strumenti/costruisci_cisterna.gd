extends "costruttore.gd"
# Aggiunge alle segrete la galleria della cisterna, dalla sala della focara alla saletta prima del cunicolo. Non tocca segrete.tscn: scrive scene/zone/cisterna.tscn (caricata insieme alle segrete),
# risorse/zone/cisterna_*, dati/griglia_segrete.bin e apre due brecce in segrete_mondo_m1_m25, _m24 e _m23. Parte sempre dagli originali in strumenti/origine. Uso (scheda video): godot --path . -s strumenti/costruisci_cisterna.gd
# Inventata: del castello di Peschici si conoscono le segrete, non una cisterna con questa pianta.
const VG:={x0=-13,z0=-1210.0,w=231,h=1026}; const B:=.4; const MU:=2.2
var So:PackedFloat32Array; var Sn:PackedFloat32Array; var Qn:PackedFloat32Array
func forme():
	strada([[-3.6,-1168.2,-2.6],[-7.4,-1163.4,-2.7],[-12,-1158,-3.6],[-15.4,-1151,-5.2],[-16.6,-1147,-5.8]],2.8,{suolo=ROCCIA})
	di(-17,-1141,6.4,-6.0,{suolo=ROCCIA})
	strada([[-15.4,-1135.6,-6.0],[-13,-1127,-7.0],[-14,-1118,-7.8],[-9.6,-1110,-8.6],[-5.4,-1104.6,-9.0],[-2.4,-1103.2,-9.0]],2.8,{suolo=ROCCIA})
	via(-7.0,-1163.9,-8.2,-1162.5,2.8,-2.68,-2.8,{suolo=ROCCIA,porta=15})
	re(-51,-39,-1146,-1137,-10,null,0,{suolo=ROCCIA}) # la casa della Baborca, sotto l'acqua: ci si arriva solo dalle due scale (script/baborca.gd)
	via(-49,-1145.6,-49,-1152,1.5,-10,-7.0,{suolo=ROCCIA}); via(-41.2,-1145.6,-41.2,-1152,2.7,-10,-7.0,{suolo=ROCCIA})
func buchi(): # vasca e colonne: solo nella griglia, la volta ci passa sopra
	buco_t(-17,-1141,1.9); buco(-50.9,-48.3,-1142.2,-1138.9); buco(-41.7,-39.4,-1140.7,-1139.0); buco(-46.2,-43.6,-1137.5,-1136.6)
	for a in 4: buco_t(-17+cos(a*PI/2+.78)*4.3,-1141+sin(a*PI/2+.78)*4.3,.45)
func leggi(A:PackedFloat32Array,x:float,z:float)->float: # fra le quattro celle vicine
	var u:=clampf((x-X0)/PA,0,W-2.0); var v:=clampf((z-Z0)/PA,0,H-2.0); var k:=int(v)*W+int(u); var a:=u-int(u); var b:=v-int(v); return lerpf(lerpf(A[k],A[k+1],a),lerpf(A[k+W],A[k+W+1],a),b)
func volta(x:float,z:float)->float:
	var d:=maxf(0,leggi(Sn,x,z)+B); var t:=minf(d/1.8,1.0); return leggi(Qn,x,z)+MU+1.15*sqrt(1-(1-t)*(1-t))+maxf(0,d-1.8)*.42+no.get_noise_2d(x*30,z*30)*.22*t
func colore(x:float,z:float,h:float)->Color: return col(0x9a8468).lerp(col(0x6a5a4c),clampf(no.get_noise_2d(x*9+h*7,z*9)+.5,0,1))
func giu(p:Vector2)->Vector3: return Vector3(p.x,leggi(Qn,p.x,p.y)-.02,p.y)
func su(p:Vector2)->Vector3: return Vector3(p.x,volta(p.x,p.y),p.y)
func guscio(): # pavimento, muri e volta: si taglia ogni quadretto lungo il bordo
	var c:=.6
	for j in int(H*PA/c):
		for i in int(W*PA/c):
			var x:=X0+i*c; var z:=Z0+j*c; if leggi(So,x+c/2,z+c/2)>.05: continue
			var q:=[Vector2(x,z),Vector2(x+c,z),Vector2(x+c,z+c),Vector2(x,z+c)]; var L:=[]; var T:=[]
			for k in 4:
				var a:Vector2=q[k]; var b:Vector2=q[(k+1)%4]; var u:=leggi(Sn,a.x,a.y)+B; var v:=leggi(Sn,b.x,b.y)+B
				if u>0: L.append(a)
				if (u>0)!=(v>0): var p:=a.lerp(b,u/(u-v)); L.append(p); T.append(p)
			if L.size()<3: continue
			var g:=P("mondo",x,z); var kp:=colore(x,z,0).darkened(.25); var kv:=colore(x,z,3)
			for k in range(1,L.size()-1):
				var a:Vector2=L[0]; var b:Vector2=L[k]; var d:Vector2=L[k+1]; g.tri(giu(a),giu(d),giu(b),kp); g.tri(su(a),su(b),su(d),kv)
			if T.size()==2:
				var a:Vector2=T[0]; var b:Vector2=T[1]; var ya:=leggi(Qn,a.x,a.y); var yb:=leggi(Qn,b.x,b.y)
				quad(g,Vector3(a.x,ya-.4,a.y),Vector3(b.x,yb-.4,b.y),Vector3(b.x,volta(b.x,b.y)+.02,b.y),Vector3(a.x,volta(a.x,a.y)+.02,a.y),colore(x,z,1))
func breccia(n:String): # toglie dalle mesh di prima quello che sta dentro la galleria nuova, spezzando i triangoli grandi
	var me:ArrayMesh=load("res://strumenti/origine/segrete_mondo_%s.res"%n); var a:=me.surface_get_arrays(0); var V:PackedVector3Array=a[0]; var K:PackedColorArray=a[Mesh.ARRAY_COLOR]; var nv:=PackedVector3Array(); var nk:=PackedColorArray(); var nn:=PackedVector3Array(); var via_:=0
	var tocca:=func(p:Array)->bool: # il triangolo passa vicino alla galleria, fuori dalle sale?
		var m:Vector3=(p[0]+p[1]+p[2])/3; var r:=maxf(m.distance_to(p[0]),maxf(m.distance_to(p[1]),m.distance_to(p[2]))); return leggi(Sn,m.x,m.z)+B>-r and leggi(So,m.x,m.z)<r+.05 and m.y>leggi(Qn,m.x,m.z)-r and m.y<volta(m.x,m.z)+r
	for i in range(0,V.size(),3):
		var no3:=(V[i+2]-V[i]).cross(V[i+1]-V[i]).normalized(); var pila:=[[V[i],V[i+1],V[i+2]]]
		while pila.size():
			var p:Array=pila.pop_back(); var l:=[p[0].distance_to(p[1]),p[1].distance_to(p[2]),p[2].distance_to(p[0])]; var k:=l.find(l.max())
			if tocca.call(p):
				if l[k]>.3: var m:Vector3=(p[k]+p[(k+1)%3])/2; pila.append([p[k],m,p[(k+2)%3]]); pila.append([m,p[(k+1)%3],p[(k+2)%3]]); continue
				var c:Vector3=(p[0]+p[1]+p[2])/3
				if leggi(Sn,c.x,c.z)+B>0 and leggi(So,c.x,c.z)<.05 and c.y>leggi(Qn,c.x,c.z)+.05 and c.y<volta(c.x,c.z): via_+=1; continue
			for q in 3: nv.append(p[q]); nk.append(K[i]); nn.append(no3)
	var A:=[]; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX]=nv; A[Mesh.ARRAY_NORMAL]=nn; A[Mesh.ARRAY_COLOR]=nk; var m2:=ArrayMesh.new(); m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A); var f:="res://risorse/zone/segrete_mondo_%s"%n
	ResourceSaver.save(m2,f+".res",ResourceSaver.FLAG_COMPRESS); var cp:=ConcavePolygonShape3D.new(); cp.backface_collision=true; cp.set_faces(nv); ResourceSaver.save(cp,f+"_forma.res",ResourceSaver.FLAG_COMPRESS); print("breccia ",n,": ",V.size()/3," -> ",nv.size()/3,", tolti ",via_)
func bocca(x:float,z:float,n:Vector2): # arco di conci attorno alla breccia
	var T:=muro(x,leggi(Qn,x,z),z,n); var g:=P("mondo",x,z); ghiera(g,T,3.3,1.9,.62,.34,col(0xa8957a))
	for s in [-1,1]: for i in 4: st(g,T,s*1.86,.24+i*.48,0,.42+.06*(i%2),.46,.5,col(0xa8957a).darkened(.06*(i%3)))
func scala(): # la scala d'ingresso: i gradini veri stanno piu' in alto della rampa di prima, si camminava dentro la pietra
	var p:="res://dati/griglia_segrete.bin"; var o:=FileAccess.get_file_as_bytes(p).decompress_dynamic(-1,FileAccess.COMPRESSION_GZIP)
	for j in range(int((-1197.4-Z0)/PA),int((-1185.0-Z0)/PA)):
		for i in range(int((-2.6-X0)/PA),int((2.6-X0)/PA)): var k:=(j*W+i)*4+2; var z:=Z0+j*PA; o.encode_s16(k,maxi(o.decode_s16(k),mini(2,int(100*(-.02-.351*(z+1196.2))))))
	var fi:=FileAccess.open(p,FileAccess.WRITE); fi.store_buffer(o.compress(FileAccess.COMPRESSION_GZIP)); fi.close()
func casa_baborca(): # grande e bella, ma nessuno la pulisce da un pezzo. Quello che si sposta (letto, mucchi, cesta, scale) lo mette script/baborca.gd
	var PI_:=col(0xa8957a); var MA:=col(0xe2ddd2); var y:=-10.0
	for s in [[-49.0,1.5,PI_,-1],[-41.2,2.7,MA,1]]: # scala di pietra, stretta, e scala di marmo, larga. A meta' c'e' un buco nel muro
		var g:=P("mondo",s[0],-1148); var l:float=s[1]
		for i in 15: var u:=(i+.5)/15; var h:=3.0*u; g.scatola(Transform3D(Basis(),Vector3(s[0],y+h-.42,-1145.9-5.9*u)),Vector3(l+.9,1.0,.42),s[2].darkened(.05*(i%3)))
		var T:=muro(s[0],y,-1145.7,Vector2(0,1)); ghiera(g,T,l+.5,1.9,.62,.3,s[2]); var bx:float=s[0]+s[3]*(l/2+.34); var r:=.13 if s[3]<0 else .3
		var b:=P("sfondo",bx,-1149); b.sasso(Transform3D(Basis().scaled(Vector3(.12,r,r)),Vector3(bx,-7.25,-1148.9)),SC,1,0,1)
		for i in 9: var a:=i*TAU/9; b.scatola(Transform3D(Basis(Vector3.RIGHT,a),Vector3(bx,-7.25,-1148.9)+Vector3(0,cos(a),sin(a))*(r+.07)),Vector3(.2,.13,.13),s[2].darkened(.1*(i%2)))
	var w:=P("legno",-45,-1141); var L:Color=LEG[1]
	for z in [-1142.1,-1139.0]: sc(w,-50.8,-48.4,y,y+(1.5 if z<-1141 else .8),z-.06,z+.06,L) # il letto: spalliere, sponde, materasso
	for x in [-50.7,-48.5]: sc(w,x-.05,x+.05,y+.35,y+.55,-1142.1,-1139,L)
	sc(P("sfondo",-49,-1141),-50.65,-48.55,y+.4,y+.68,-1142,-1139.1,col(0xcfc4a8))
	sc(w,-41.7,-39.5,y+.86,y+.94,-1140.7,-1139.0,LEG[2]); for x in [-41.55,-39.65]: for z in [-1140.55,-1139.15]: sc(w,x-.06,x+.06,y,y+.88,z-.06,z+.06,L)
	sc(w,-38.95,-38.75,y+1.0,y+2.5,-1143.2,-1141.9,LEG[2]); sc(P("luce",-39,-1142.5),-38.98,-38.9,y+1.1,y+2.4,-1143.1,-1142.0,col(0x5f8a92)) # lo specchio
	for h in [1.5,2.1]:
		sc(w,-46.2,-43.6,y+h,y+h+.06,-1137.0,-1136.6,L) # la piattaia, sopra la madia
		for i in 6: P("sfondo",-45,-1137).sasso(Transform3D(Basis().scaled(Vector3(.16,.17,.03)),Vector3(-45.95+i*.42,y+h+.22,-1136.8)),[col(0xe8dfc8),col(0x7fa0a8),col(0xc98a5a)][i%3],1,.02,i)
	sc(w,-46.2,-43.6,y,y+.95,-1137.5,-1136.7,LEG[0]); sc(w,-46.3,-43.5,y+.95,y+1.03,-1137.6,-1136.6,LEG[2])
	for q in [[-39.5,-1137.6],[-50.5,-1144.9],[-50.6,-1137.6]]: anfora(q[0],y,q[1],.85)
	var t:=P("luce",-45,-1141); for i in 1: tondo(t,-47.2,-1138.9,volta(-47.2,-1138.9)-.16,volta(-47.2,-1138.9)-.1,1.5,1.5,col(0x4f8f9c),18) # il fondo della vasca, visto da sotto
	var o:=P("mondo",-45,-1139); for i in 14: var a:=i*TAU/14; o.scatola(Transform3D(Basis(Vector3.UP,-a),Vector3(-47.2+cos(a)*1.66,volta(-47.2,-1138.9)-.14,-1138.9+sin(a)*1.66)),Vector3(.36,.3,.78),PI_.darkened(.05*(i%3)))
	lume(Vector3(-47,-7.2,-1139.3),11,5.0,Color(.45,.85,1)); lume(Vector3(-43.6,-7.0,-1142.6),11,4.5,Color(.4,.8,.95)); lume(Vector3(-40.6,-8.3,-1139.9),5.5,1.8); lume(Vector3(-49.4,-8.0,-1142.6),5,1.6); lume(Vector3(-49,-5.6,-1150),5,1.2,Color(.6,.8,1)); lume(Vector3(-41.2,-5.6,-1150),5,1.2,Color(.6,.8,1))
	lanterna(Vector3(-40.6,y+.95,-1139.5),Vector3(1,0,0))
func _init():
	var t0:=Time.get_ticks_msec(); comincia("segrete",-55.0,-1210.0,441,1026)
	var ve:=[["res://strumenti/origine/griglia_segrete.bin",VG,-13.0,33.2,-1210.0,-1004.8,0.0]]; VE=ve; griglia(); So=S.duplicate(); VE=[]; forme(); griglia(); Sn=S.duplicate(); Qn=Q.duplicate(); VE=ve; buchi(); griglia(); scala()
	nome="cisterna"; guscio(); for n in ["m1_m25","m1_m24","m1_m23"]: breccia(n)
	bocca(-5.6,-1165.7,Vector2(.62,-.78)); bocca(-4.4,-1104.0,Vector2(.9,.43))
	var g:=P("mondo",-17,-1141); var PI_:=col(0xa8957a) # la vasca al centro e quattro colonne
	for i in 14: var a:=i*TAU/14; g.scatola(Transform3D(Basis(Vector3.UP,-a),Vector3(-17+cos(a)*1.62,-5.6,-1141+sin(a)*1.62)),Vector3(.36,1.0,.76),PI_.darkened(rng.randf()*.15))
	tondo(g,-17,-1141,-6.1,-5.32,1.5,1.5,col(0x141c22),14)
	for a in 4: var x:=-17+cos(a*PI/2+.78)*4.3; var z:=-1141+sin(a*PI/2+.78)*4.3; tondo(g,x,z,-6.1,-5.7,.46,.42,PI_,8); tondo(g,x,z,-5.7,volta(x,z)+.2,.3,.27,PI_.darkened(.1),8,.02); tondo(g,x,z,volta(x,z)-.75,volta(x,z)-.4,.3,.5,PI_,8)
	var o:=P("sfondo",-17,-1141); for a in 4: # basi, capitelli e costoloni verso la vasca e verso i muri
		var an:=a*PI/2+.78; var d:=Vector3(cos(an),0,sin(an)); var p:=Vector3(-17,0,-1141)+d*4.3; tondo(o,p.x,p.z,-6.05,-5.86,.56,.54,PI_.darkened(.1),12); tondo(o,p.x,p.z,-5.72,-5.62,.36,.36,PI_,12); tondo(o,p.x,p.z,volta(p.x,p.z)-.42,volta(p.x,p.z)-.3,.56,.56,PI_,12)
		var pr:=p+Vector3.UP*(volta(p.x,p.z)-.3); for i in range(1,8): var r:=4.3*(1-i/7.0); var q:=Vector3(-17+d.x*r,0,-1141+d.z*r); q.y=volta(q.x,q.z)-.1; trave(o,pr,q,.14,PI_.darkened(.05*(i%2)),6); pr=q
	for j in 2: for i in 14: var a:=(i+.5*j)*TAU/14; o.scatola(Transform3D(Basis(Vector3.UP,-a),Vector3(-17+cos(a)*1.84,-5.82+j*.42,-1141+sin(a)*1.84)),Vector3(.1,.36,.74),PI_.darkened(rng.randf()*.2)) # i conci della vera
	for i in 16: var x:=-17+cos(i*2.4)*(2.6+(i%4)*.8); var z:=-1141+sin(i*2.4)*(2.6+(i%4)*.8); o.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(.16,.09,.13)*rng.randf_range(.6,1.4)),Vector3(x,-5.97,z)),PI_.darkened(.25),1,.25,i) # ciottoli
	for q in [[-21.0,-1136.8],[-21.4,-1138.2],[-13.2,-1144.9]]: anfora(q[0],-6,q[1],.9)
	fiaccola(Vector3(-23.1,-4.2,-1141),Vector3(1,0,0)); fiaccola(Vector3(-10.9,-4.2,-1141.6),Vector3(-1,0,0)); fiaccola(Vector3(-15.55,-6.0,-1121),Vector3(.95,0,.1)); lume(Vector3(-17,-4.2,-1141),7,1.0,Color(.45,.65,1)); lume(Vector3(-10.2,-1.3,-1160.2),6.5,2.2)
	casa_baborca(); solo_pezzi=true; finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
