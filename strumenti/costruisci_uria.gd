extends "costruttore.gd"
# Uria, la citta' sotto il lago di Varano. Scrive scene/zone/uria.tscn, dati/griglia_uria.bin e risorse/zone/uria_*.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_uria.gd [-- griglia], poi --import
# La leggenda: Uria punita col diluvio, il re Tauro, Nunzia che lancia il gomitolo e ferma l'acqua davanti a casa sua, oggi la chiesa dell'Annunziata sulla riva. Campane, mura e un campanile sul fondo.
# Inventata la pianta: riva, scala nell'acqua, porta, via, piazza col campanile; a levante il Bagno, a ponente il canneto, in mezzo la via delle stele; il foro, il cancello del re, la sala.
# Le stele scolpite sono quelle daunie (Siponto, VII-VI secolo a.C.). Le tre campane, il filo e le anime sono in script/uria.gd
const PELO:=0.0; const SALA:=Vector3(0,-9,5564); const CAMPANE:=[[-41.5,5498.5],[3.0,5477.2],[39.0,5503.0]]; var K:=[]; var C:=[]; const TE:=[0x8a5a48,0x7a4c40,0x96685a]
func forme():
	var t:={suolo=TERRA}; var c:={suolo=CHIANCHE}
	re(-7,7,5403,5414,.9,null,0,t); via(0,5413.4,0,5430,4.6,.9,-5.2,{passi=26}); strada([[0,5432.3,-5.35],[1.5,5438,-7.4],[0,5447,-9]],4.6,t); di(0,5449,4.4,-9,c); for s in [-1,1]: buco(s*3.95-1.55,s*3.95+1.55,5445,5449)
	strada([[0,5450,-9],[-1.6,5460,-9.3],[0,5473,-9.6]],5,c); di(0,5484,11,-9.6,c); buco(4.4,8.2,5486.6,5490.4) # il campanile
	strada([[-9,5484,-9.6],[-20,5479,-9.9],[-31,5483,-10.3],[-37,5490,-10.6]],4,c); di(-38,5495,8,-10.6,c); strada([[-38,5502,-10.6],[-35,5515,-10.8],[-24,5525,-10.7],[-9,5532,-10.6]],3.8,c)
	strada([[9,5485,-9.6],[20,5481,-10.2],[30,5487,-11]],4,t); di(35,5498,10,-11.2,t); strada([[34,5507,-11.2],[30,5519,-11],[20,5527,-10.8],[8,5532,-10.6]],3.8,t)
	strada([[0,5494,-9.6],[1.5,5508,-10],[0,5523,-10.6]],4.6,c); di(0,5532,9.5,-10.6,c); buco_t(-5.2,5535.4,.8); buco_t(5.2,5535.4,.8)
	via(0,5540.9,0,5543.4,4.2,-10.6,null,{porta=20,suolo=CHIANCHE}); via(0,5543,0,5549.6,5,-10.6,-9,{passi=9}); via(0,5549.3,0,5551.2,5,-9,null,{porta=19,suolo=CHIANCHE}); di(SALA.x,SALA.z,14,SALA.y,c); via(0,5577,0,5581,3.4,-9,null,c)
	for q in CAMPANE: for s in [-1,1]: buco_t(q[0]+s*1.15,q[1],.3)
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var d:float=f[0]; var terra_:=smoothstep(5424,5408,z) # la riva e' asciutta, il resto e' fondo di lago
	var n:float=f[1]+no.get_noise_2d(x*1.6,z*1.6)*3.5*smoothstep(1.5,9,d)+smoothstep(14,54,d)*lerpf(6.5,5,terra_)+terra_*smoothstep(5404,5382,z)*7.0
	return lerpf(f[1]-.08,n,smoothstep(.5,4,d))
func colore_suolo(p:Vector3,n:Vector3)->Color: # sabbia e fango, alghe; sulla riva terra e canne
	if p.y>-.5: return col(0x7a6a48).lerp(col(0x5a6a3a),clampf(no.get_noise_2d(p.x*3,p.z*3)+.6,0,1))
	if n.y<.7: return col(0x5f6f68)
	return col(0x6f7a66).lerp(col(0x3f5a4a),clampf(no.get_noise_2d(p.x*2.4,p.z*2.4)*1.8+.35,0,1)).lerp(col(0xa39a7c),clampf(no.get_noise_2d(p.x*4+70,p.z*4)*2-.2,0,1))
func colore_gradino()->Color: return col(0xb0ab94)
func riparo(x:float,z:float,_y:float)->Dictionary:
	if z>5549.5: return {} if absf(x)<3.2 and z<5552 else {h=1.5,k=C,s=.8}
	if z<5414.5: return {tipo="secco",h=.8,k=K}
	if z<5447: return {tipo="sassi",h=.6,k=[col(0x7d8672),col(0x8f9a86)],dove="roccia"}
	if x>8 and z>5478: return {tipo="sassi",h=.55,k=[col(0x66705a),col(0x7d8672)],dove="roccia"}
	return {tipo="secco",h=1.0,k=K}
# ---- le case: conci grandi, tetto di tegole sfondato, una fascia dipinta come sui vasi dauni ----
func fascia(T:Transform3D,w:float,y:float,dz:float):
	var g:=P("sfondo",T.origin.x,T.origin.z); var n:=int(w/.42); st(g,T,0,y,dz,w,.05,.04,col(0x6a2f26)); st(g,T,0,y+.44,dz,w,.05,.04,col(0x6a2f26))
	for i in n: var x:=-w/2+(i+.5)*w/n; g.tri(T*Vector3(x-.19,y+.04,dz+.03),T*Vector3(x+.19,y+.04,dz+.03),T*Vector3(x,y+.4,dz+.03),col(0x7a3428) if i%2 else col(0x2f2a2c)); g.tri(T*Vector3(x+.19,y+.04,dz+.03),T*Vector3(x-.19,y+.04,dz+.03),T*Vector3(x,y+.4,dz+.03),col(0x7a3428) if i%2 else col(0x2f2a2c))
func casa_u(T:Transform3D,w:float,h:float,d:float):
	var g:=P("mondo",T.origin.x,T.origin.z); var k:Color=caso(K); var rotta:=rng.randf()<.42; var x0:=-w/2; st(g,T,0,h/2-1,-d/2,w,h+2,d,k)
	if not rotta: # due falde basse
		for s in [-1,1]: for i in 5: var u:=(i+.5)/5; P("mondo",T.origin.x,T.origin.z).scatola(T*Transform3D(Basis(Vector3.RIGHT,s*.3),Vector3(0,h+.1+(1-u)*d*.155,-d/2+s*u*d*.53)),Vector3(w+.5,.13,d*.125),col(caso_t()))
		st(g,T,0,h+.14+d*.155,-d/2,w+.5,.16,.3,col(TE[0]).darkened(.2))
	else: # muri smozzicati
		for i in 9: var x:=x0+(i+.5)*w/9; var a:=rng.randf_range(.1,1.5)*(.4+absf(i-4)*.22); st(g,T,x,h+a/2,-.2,w/9,a,.42,k); if i%3==0: st(g,T,x,h+a*.4,-d+.2,w/9,a*.8,.42,k)
		for i in 5: P("mondo",T.origin.x,T.origin.z).sasso(T*Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(.3,.2,.34)*rng.randf_range(.7,1.3)),Vector3(rng.randf_range(x0+.5,-x0-.5),.1,.16)),k,1,.2,i)
	var px:=rng.randf_range(-w*.22,w*.22); var s_:=P("sfondo",T.origin.x,T.origin.z); var b:=Vector3(px,0,.03) # porta piu' stretta in alto
	quad(s_,T*(b+Vector3(-.62,0,0)),T*(b+Vector3(.62,0,0)),T*(b+Vector3(.5,2.1,0)),T*(b+Vector3(-.5,2.1,0)),SC); st(g,T,px,2.22,.06,1.6,.26,.24,k.lightened(.1)); for s in [-1,1]: st(g,T,px+s*.7,1.05,.06,.2,2.1,.2,k.lightened(.07))
	if w>4: var fx:=-signf(px+.01)*w*.3; quad(s_,T*Vector3(fx-.3,1.5,.03),T*Vector3(fx+.3,1.5,.03),T*Vector3(fx+.26,2.3,.03),T*Vector3(fx-.26,2.3,.03),SC); st(g,T,fx,1.44,.05,.9,.1,.2,k.lightened(.1))
	if h>2.9: fascia(T,w,h-.62,.03)
	if rng.randf()<.3: P("luce",T.origin.x,T.origin.z).sasso(T*Transform3D(Basis().scaled(Vector3(.1,.14,.1)),Vector3(px,1.0,.06)),col(0x8fe0d0),1,.1); lume(T*Vector3(px,1.3,1.0),6,1.5,Color(.45,1,.85)) # dentro qualcuno ha ancora il lume
	alga(T*Vector3(-w/2+.1,h*.6,.1),4)
func caso_t()->int: return TE[rng.randi()%3]
func alga(p:Vector3,n:int): # nastri verdi che pendono
	for i in n: var q:=p+Vector3(rng.randf_range(-.25,.25),rng.randf_range(-.3,.3),rng.randf_range(-.1,.1)); var l:=rng.randf_range(.6,1.5); P("fino",p.x,p.z).tubo([[q,Vector3(.05,0,0),Vector3(0,0,.02),col(0x3f6a48)],[q+Vector3(rng.randf_range(-.12,.12),-l*.5,.05),Vector3(.07,0,0),Vector3(0,0,.015),col(0x4f7a4c)],[q+Vector3(rng.randf_range(-.2,.2),-l,0),Vector3(.01,0,0),Vector3(0,0,.005),col(0x3a5a40)]],4)
# ---- la riva ----
func annunziata(): # la casa di Nunzia: una navata piccola, campanile a vela, bianca di calce
	var T:=muro(6.6,.9,5408.6,Vector2(-1,0)); var g:=P("mondo",9,5408); var k:=col(0xefe8d8); st(g,T,0,1.4,-3.6,5.6,4.8,7.2,k)
	for s in [-1,1]: quad(g,T*Vector3(s*3.1,3.7,.3),T*Vector3(0,5.5,.3),T*Vector3(0,5.5,-7.5),T*Vector3(s*3.1,3.7,-7.5),col(0xa8604a)); quad(g,T*Vector3(0,5.44,.3),T*Vector3(s*3.1,3.64,.3),T*Vector3(s*3.1,3.64,-7.5),T*Vector3(0,5.44,-7.5),col(0x6a4034))
	g.tri(T*Vector3(-2.8,3.75,.0),T*Vector3(2.8,3.75,.0),T*Vector3(0,5.45,.0),k); g.tri(T*Vector3(2.8,3.75,.0),T*Vector3(-2.8,3.75,.0),T*Vector3(0,5.45,.0),k)
	for s in [-1,1]: st(g,T,s*.62,6.0,-.1,.34,1.7,.5,k)
	st(g,T,0,6.95,-.1,1.7,.3,.6,k); g.cono(T*Transform3D(Basis(),Vector3(0,7.1,-.1)),.5,.0,.5,k,4); g.tubo([[T*Vector3(0,5.75,-.1),T.basis.z*.24,T.basis.x*.24,col(0x8a6a38)],[T*Vector3(0,6.1,-.1),T.basis.z*.16,T.basis.x*.16,col(0x9a7a44)],[T*Vector3(0,6.3,-.1),T.basis.z*.05,T.basis.x*.05,col(0x8a6a38)]],9)
	trave(P("legno",9,5408),T*Vector3(0,7.5,-.1),T*Vector3(0,8.4,-.1),.03,FE); trave(P("legno",9,5408),T*Vector3(-.25,8.1,-.1),T*Vector3(.25,8.1,-.1),.03,FE)
	st(P("legno",9,5408),T,0,1.1,.04,1.3,2.2,.1,LEG[1]); st(g,T,0,2.32,.08,1.8,.22,.3,col(0xcdbf9f)); for s in [-1,1]: st(g,T,s*.78,1.1,.08,.22,2.3,.3,col(0xcdbf9f))
	g.sasso(T*Transform3D(Basis().scaled(Vector3(.42,.42,.06)),Vector3(0,3.5,.02)),SC,1,0); segna(T,5.8,7.4); lanterna(T*Vector3(1.5,2.3,.05),T.basis.z); lume(T*Vector3(0,2,1.6),8,2.2)
	trave(P("legno",5,5411),Vector3(4.9,.9,5411.4),Vector3(4.9,1.35,5411.4),.05,LEG[0]); tondo(P("legno",5,5411),4.9,5411.4,1.35,1.42,.3,.3,LEG[2],9) # lo sgabello di Nunzia
func filo(): # il gomitolo di Nunzia si e' srotolato fin qui: la strada e' sua
	var L:=[[[4.6,5410.6],[2.0,5412.6],[.7,5416],[-.5,5424],[.9,5432],[1.9,5438],[.4,5447],[-.9,5455],[-1.9,5462],[.6,5470],[1.2,5477],[-.8,5483],[.8,5493],[2.0,5508],[-.5,5518],[.6,5528],[-.3,5534],[.3,5540.4]],
		[[-.8,5483],[-8,5484.6],[-19,5479],[-30,5482.4],[-36,5489],[-40,5496],[-41.5,5498.2]],[[-.8,5483],[8,5483.6],[19,5481.4],[29,5487],[34,5496],[38.6,5502.6]],[[-41.3,5498.6],[-38.6,5503],[-35,5514],[-24,5524.6],[-10,5531.6],[-.3,5534]],[[38.8,5503.2],[34.4,5508],[30,5518.6],[20,5526.6],[9,5531.6],[-.3,5534]]]
	for r in L:
		for i in r.size()-1:
			var a:=Vector2(r[i][0],r[i][1]); var b:=Vector2(r[i+1][0],r[i+1][1]); var n:=maxi(1,int(a.distance_to(b)/.7)); var d:=(b-a).orthogonal().normalized()
			for j in n: var p:=a.lerp(b,float(j)/n)+d*.16*sin((i+float(j)/n)*9)*(1 if j else 0); var q:=a.lerp(b,float(j+1)/n)+d*.16*sin((i+float(j+1)/n)*9)*(1 if j<n-1 else 0); trave(P("luce",p.x,p.y),Vector3(p.x,qs(p.x,p.y)+.05,p.y),Vector3(q.x,qs(q.x,q.y)+.05,q.y),.028,col(0xe0603a),4)
# ---- la citta' ----
func porta_uria(): # due torri basse e l'architrave
	for s in [-1,1]: var x:float=s*3.9; sc(P("mondo",x,5447),x-1.3,x+1.3,-11,-3.6-.9*(s+1),5445.4,5448.6,K[0]); sc(P("mondo",x,5447),x-1.45,x+1.45,-9.2,-8.5,5445.2,5448.8,C[0]); fascia(muro(x,-9,5445.4,Vector2(0,-1)),2.5,3.4,.03); fascia(muro(x,-9,5448.6,Vector2(0,1)),2.5,3.4,.03); alga(Vector3(x,-5.2,5445.3),7)
	P("mondo",0,5447).scatola(Transform3D(Basis(Vector3.BACK,.05),Vector3(0,-4.5,5447)),Vector3(7.4,.8,2.0),C[1])
	for s in [-1,1]: toro_testa(Transform3D(Basis(Vector3.UP,PI),Vector3(s*1.5,-4.6,5445.9)),.8)
func toro_testa(T:Transform3D,s:float): # la testa di toro scolpita: il segno del re
	var g:=P("mondo",T.origin.x,T.origin.z); var k:=col(0xc9c0a4); var R_:=T.scaled_local(Vector3.ONE*s); g.tubo([[R_*Vector3(0,.18,-.1),R_.basis.x*.36,R_.basis.y*.34,k],[R_*Vector3(0,.12,.25),R_.basis.x*.3,R_.basis.y*.3,k],[R_*Vector3(0,-.12,.6),R_.basis.x*.19,R_.basis.y*.18,k],[R_*Vector3(0,-.18,.78),R_.basis.x*.17,R_.basis.y*.14,k.darkened(.15)]],9)
	for e in [-1,1]: g.tubo([[R_*Vector3(e*.28,.4,0),R_.basis.y*.1,R_.basis.z*.1,k],[R_*Vector3(e*.66,.5,.05),R_.basis.y*.08,R_.basis.z*.08,k],[R_*Vector3(e*.86,.84,.18),R_.basis.y*.045,R_.basis.z*.045,k],[R_*Vector3(e*.8,1.12,.3),R_.basis.y*.008,R_.basis.z*.008,k]],6); g.sasso(R_*Transform3D(Basis().scaled(Vector3(.06,.06,.05)),Vector3(e*.25,.2,.3)),SC,0,0)
func stele(x:float,z:float,giro:float,s:float,storta:=.0): # lastra daunia: testa piccola, vesti incise
	var T:=Transform3D(Basis(Vector3.UP,giro)*Basis(Vector3.BACK,storta),Vector3(x,qs(x,z)-.1,z)).scaled_local(Vector3.ONE*s); var g:=P("mondo",x,z); var k:=col(0xd2c9ae); var n:=col(0x6f4a3c); st(g,T,0,.9,0,.95,1.9,.2,k); st(g,T,0,1.86,0,1.1,.16,.22,k); g.sasso(T*Transform3D(Basis().scaled(Vector3(.18,.24,.15)),Vector3(0,2.16,0)),k,1,.04)
	for e in [-1,1]:
		var F:=T*Transform3D(Basis(Vector3.UP,PI*.5*(1-e)),Vector3(0,0,e*.102)); var q:=P("sfondo",x,z); for y in [.3,.62,1.3,1.62]: st(q,F,0,y,.004,.84,.03,.012,n)
		for i in 6: var a:=-.35+i*.14; q.tri(F*Vector3(a-.06,.34,.008),F*Vector3(a+.06,.34,.008),F*Vector3(a,.58,.008),n); q.tri(F*Vector3(a+.06,.34,.008),F*Vector3(a-.06,.34,.008),F*Vector3(a,.58,.008),n)
		for i in 2: st(q,F*Transform3D(Basis(Vector3.BACK,.5-i),Vector3((i*2-1)*.18,.95,.004)),0,0,0,.5,.07,.012,n) # le braccia incise
		st(q,F,0,1.46,.004,.2,.16,.014,n)
	occupa(x,z,.6*s)
func campanile(): # l'unica cosa che esce dal lago: si vede la croce
	var x:=6.3; var z:=5488.5; var g:=P("mondo",x,z); var y:=-9.6; for i in 3: var h0:=y-.6+i*4.3; sc(g,x-1.7+.08*i,x+1.7-.08*i,h0,h0+4.3,z-1.7+.08*i,z+1.7-.08*i,K[i]); sc(g,x-1.9,x+1.9,h0+4.15,h0+4.45,z-1.9,z+1.9,C[0])
	for s in [-1,1]: for e in [-1,1]: sc(g,x+s*1.15-.3,x+s*1.15+.3,y+12.5,y+14.4,z+e*1.15-.3,z+e*1.15+.3,K[1])
	sc(g,x-1.8,x+1.8,y+14.3,y+14.6,z-1.8,z+1.8,C[0]); g.cono(Transform3D(Basis(Vector3.UP,PI/4),Vector3(x,y+14.6,z)),2.3,.1,1.9,col(TE[1]),4); trave(P("legno",x,z),Vector3(x,y+16.4,z),Vector3(x,y+18,z),.06,FE); trave(P("legno",x,z),Vector3(x-.45,y+17.4,z),Vector3(x+.45,y+17.4,z),.06,FE)
	for n in [Vector2(0,-1),Vector2(-1,0)]: for i in 2: var T:=muro(x+n.x*(1.72-.08*i),y+1.6+i*4.2,z+n.y*(1.72-.08*i),n); quad(P("sfondo",x,z),T*Vector3(-.35,0,.02),T*Vector3(.35,0,.02),T*Vector3(.35,1.5,.02),T*Vector3(-.35,1.5,.02),SC)
	alga(Vector3(x-1.9,y+4.4,z-1.9),10); alga(Vector3(x+1.9,y+8.7,z-1.9),10); occupa(x,z,2.4)
func bagno(): # a levante: la vasca delle terme, con le colonne
	var g:=P("mondo",-38,5495)
	for i in 11:
		var a:=i*TAU/11+.2; var p:=Vector2(-38+sin(a)*9.1,5495+cos(a)*9.1); if ds(p.x,p.y)>-.4: continue
		colonna(p.x,-10.6,p.y,[4.6,2.2,4.6,3.4,1.4][i%5],i%5 in [0,2])
	tondo(g,-38,5495,-10.62,-10.5,3.2,3.2,C[1],18); tondo(P("luce",-38,5495),-38,5495,-10.5,-10.48,2.5,2.5,col(0x1f5a58),18); lume(Vector3(-38,-9.6,5495),9,1.6,Color(.4,1,.9))
func colonna(x:float,y:float,z:float,h:float,intera:bool): var g:=P("mondo",x,z); tondo(g,x,z,y-.4,y+.25,.62,.58,C[0],10); g.tubo([[Vector3(x,y+.25,z),Vector3(0,0,.44),Vector3(.44,0,0),K[1]],[Vector3(x,y+h*.5,z),Vector3(0,0,.42),Vector3(.42,0,0),K[1]],[Vector3(x+.02,y+h,z),Vector3(0,0,.37),Vector3(.37,0,0),K[1]]],11,true,true,.03); if intera: sc(g,x-.58,x+.58,y+h,y+h+.34,z-.58,z+.58,C[0])
func canneto(): # a ponente: le canne dove muggisce il prelato
	var n:=0
	for i in 5200:
		var x:=rng.randf_range(14,58); var z:=rng.randf_range(5474,5534); var d:float=fuori(x,z)[0]; if d<.35 or d>7.5 or n>1100 or rng.randf()<d*.1: continue
		n+=1; var y:=_qt(x,z,.6)-.1; var h:=rng.randf_range(2.6,5.4); var o:=Vector3(rng.randf_range(-.5,.5),h,rng.randf_range(-.5,.5)); var k:Color=[col(0x8a8a4e),col(0x6f7f48),col(0xa39a5c)][i%3]; var g:=P("fino" if d>2 else "sfondo",x,z); g.tubo([[Vector3(x,y,z),Vector3(.035,0,0),Vector3(0,0,.035),k.darkened(.2)],[Vector3(x,y,z)+o,Vector3(.012,0,0),Vector3(0,0,.012),k]],3)
		if i%3==0: g.tubo([[Vector3(x,y,z)+o*.93,Vector3(.05,0,0),Vector3(0,0,.05),col(0x5a4030)],[Vector3(x,y,z)+o*1.03,Vector3(.05,0,0),Vector3(0,0,.05),col(0x5a4030)]],5)
		var t:=rng.randf()*TAU; var p:=Vector3(x,y,z)+o*.5; g.tubo([[p,Vector3(.03,0,0),Vector3(0,0,.01),k],[p+Vector3(cos(t)*.5,.5,sin(t)*.5),Vector3(.02,0,0),Vector3(0,0,.01),k],[p+Vector3(cos(t)*.95,.25,sin(t)*.95),Vector3(.003,0,0),Vector3(0,0,.003),k]],3)
func sala(): # la sala del re, scoperchiata: colonne, il trono, i tori
	var c:=SALA
	for i in 16:
		var a:=(i+.5)*TAU/16; if cos(a)<-.95: continue
		colonna(c.x+sin(a)*15.4,c.y,c.z+cos(a)*15.4,[6.4,6.4,3.0,6.4,4.6][i%5],i%5 in [0,1,3])
	for i in 24:
		var a:=i*TAU/24; if absf(sin(a))<.3: continue
		P("mondo",c.x+sin(a)*18,c.z+cos(a)*18).scatola(Transform3D(Basis(Vector3.UP,a),Vector3(c.x+sin(a)*18,c.y+1.6,c.z+cos(a)*18)),Vector3(4.9,rng.randf_range(4.5,8.5),1.0),caso(K))
	for s in [-1,1]: toro_testa(Transform3D(Basis(Vector3.UP,PI-s*.3),Vector3(s*4.0,c.y+3.0,5578.6)),1.5); sc(P("mondo",s*4,5579),s*4-1.1,s*4+1.1,c.y-.5,c.y+2.6,5577.9,5580.4,K[0])
	for s in [-1,1]: fiaccola_u(Vector3(s*3.0,-9,5550.0)); fiaccola_u(Vector3(s*11.9,c.y,c.z+8.6)); fiaccola_u(Vector3(s*13.8,c.y,c.z-5))
	for s in [-1,1]: sc(P("mondo",s*3.2,5542),s*3.2-.95,s*3.2+.95,-12,-6.2,5541.2,5543.2,K[0]); toro_testa(Transform3D(Basis(Vector3.UP,PI),Vector3(s*3.2,-7.6,5541.2)),.7)
	P("mondo",0,5542).scatola(Transform3D(Basis(),Vector3(0,-5.9,5542.2)),Vector3(8.6,.7,1.8),C[0]); for s in [-1,1]: colonna(s*5.2,-10.6,5535.4,4.4 if s>0 else 2.4,s>0)
func fiaccola_u(p:Vector3): var g:=P("mondo",p.x,p.z); tondo(g,p.x,p.z,p.y-.3,p.y+1.1,.24,.16,C[0],8); tondo(g,p.x,p.z,p.y+1.1,p.y+1.35,.2,.42,C[1],10); P("luce",p.x,p.z).sasso(Transform3D(Basis().scaled(Vector3(.3,.24,.3)),p+Vector3(0,1.5,0)),col(0x6fe8d0),1,.2); lume(p+Vector3(0,2.0,0),9,2.2,Color(.4,1,.85)) # bracieri che sott'acqua fanno luce fredda
func sparsi():
	for q in [[-7.4,5480.4,1.0],[-6.6,5481.0,.8],[7.6,5480.6,1.1],[-44,5491.4,1],[-43.2,5490.6,.8],[-6.6,5527.6,1],[6.8,5528,.9],[29.4,5503.8,1]]: if ds(q[0],q[1])>-9: anfora(q[0],qs(q[0],q[1]),q[1],q[2])
	barca(44.4,qs(40,5494)-.1,5492.4,.6,TINTE[1],1.1,.35); barca(-15.5,_qt(-15.5,5503,2)+.1,5503,1.9,TINTE[0],1.15,-.3); barca(15,_qt(15,5506,2)+.1,5507,.3,TINTE[2],1.1,.4)
	for q in [[3.4,5500,.5,1.0,.03],[-2.6,5504,1.1,1.05,-.05],[4.9,5511,.0,1.1,.08],[-2.0,5516,1.4,1.0,.02],[3.4,5520,.3,.95,-.1],[-10.6,5536.6,2.4,1.15,.04],[10.6,5536.4,-2.4,1.1,-.04],[-4.6,5457,1.5,1,.1],[2.8,5466,-1.5,1,-.07]]: if ds(q[0],q[1])<-.35: stele(q[0],q[1],q[2],q[3],q[4])
func _init():
	var t0:=Time.get_ticks_msec(); comincia("uria",-60.0,5396.0,600,970); no.seed=31; forme(); griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	K=[col(0xc2baa2),col(0xb0aa94),col(0xcfc7ae),col(0xa29c88)]; C=[col(0xd6cdb2),col(0xbdb49a),col(0xaaa18a)]
	mat_di.roccia=mat("terra","roccia_uria",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),mare=-40.0,scala=.3,forza=.9})
	annunziata(); porta_uria(); campanile(); bagno(); sala(); sparsi()
	for s in [-1,1]: occupa_r(s*3.9-1.5,s*3.9+1.5,5445,5449); occupa_r(s*3.2-1.2,s*3.2+1.2,5541,5543.4)
	occupa_r(-22,22,5548,5590)
	print("T pezzi ",Time.get_ticks_msec()-t0)
	schiera(func(x,z,_y): return [] if z<5450 or z>5541 or x>10 and z>5478 and z<5534 or Vector2(x+38,z-5495).length()<9.6 else [2.7,4.6],casa_u)
	print("T case ",Time.get_ticks_msec()-t0); ripari(); pavimenti(); print("T pav ",Time.get_ticks_msec()-t0); canneto(); filo(); print("T canne ",Time.get_ticks_msec()-t0); terreno(-96,96,5372,5612,1.8,mat_di.roccia,colore_suolo)
	for i in 130: # massi e case lontane, sul fondo
		var x:=rng.randf_range(-80,80); var z:=rng.randf_range(5430,5596); var d:float=fuori(x,z)[0]; if d<3 or not fuori_mappa(x,z) and occ[_i(x,z)] or Vector2(x,z-5564).length()<20: continue
		var r:=rng.randf_range(.5,1.8); P("roccia",x,z).sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(r,r*.7,r)),Vector3(x,_qt(x,z,2),z)),[col(0x7d8672),col(0x5f6f68)][i%2],1,.25,i)
	for i in 46: var a:=rng.randf()*TAU; var r:=rng.randf_range(20,48); var x:=sin(a)*r*1.1; var z:=5500+cos(a)*r*1.3; if fuori(x,z)[0]>9 and z<5545 and z>5452: casa_u(Transform3D(Basis(Vector3.UP,rng.randf()*TAU),Vector3(x,_qt(x,z,3)-.2,z)),rng.randf_range(4,6),rng.randf_range(2.4,4.0),4.5)
	for i in 420: # canne asciutte sulla riva
		var x:=rng.randf_range(-44,44); var z:=rng.randf_range(5398,5421); if fuori(x,z)[0]<1.2 or not fuori_mappa(x,z) and occ[_i(x,z)]: continue
		var y:=_qt(x,z,.6)-.1; var h:=rng.randf_range(1.6,3.2); P("sfondo",x,z).tubo([[Vector3(x,y,z),Vector3(.03,0,0),Vector3(0,0,.03),col(0x8f8a50)],[Vector3(x+rng.randf_range(-.3,.3),y+h,z+.1),Vector3(.01,0,0),Vector3(0,0,.01),col(0xb0a468)]],3)
	print("T terreno ",Time.get_ticks_msec()-t0)
	prato(-58,58,5400,5585,15000,func(x,z): var d:=ds(x,z); return [] if not fuori_mappa(x,z) and occ[_i(x,z)] or d>.3 or d>-.3 and rng.randf()<.5 or no.get_noise_2d(x*3,z*3)<-.05 else [1.0,qs(x,z)+.02 if d>-.3 else _qt(x,z,1.6)],.0)
	var M_:=Node3D.new(); nodo(R,M_,"Mare"); var pm:=PlaneMesh.new(); pm.size=Vector2(1800,1800); var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.position=Vector3(0,PELO,5480); mi.material_override=load("res://materiali/mare_uria.tres"); mi.cast_shadow=0; nodo(M_,mi,"Pelo")
	var cm:=CylinderMesh.new(); cm.top_radius=260; cm.bottom_radius=260; cm.height=60; cm.cap_top=false; cm.radial_segments=32; var ci:=MeshInstance3D.new(); ci.mesh=cm; ci.position=Vector3(0,PELO-30.05,5490); ci.cast_shadow=0; var bu:=StandardMaterial3D.new(); bu.shading_mode=0; bu.cull_mode=2; bu.albedo_color=Color(.01,.06,.08); ci.material_override=bu; nodo(M_,ci,"Buio") # da sotto non si vede il cielo
	focare([[24,-3.6,.9,5409.4],[25,-6.4,-10.6,5530.2]],[["N8",0,-6.6,5550.2,6.0]]); finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
