extends "costruttore.gd"
# Costruisce Vieste. Scrive scene/zone/vieste.tscn, dati/griglia_vieste.bin e risorse/zone/vieste_*. La spiaggia del Pizzomunno resta scene/spiaggia.tscn.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_vieste.gd [-- griglia]
# Pianta da Google Maps, a un terzo circa. Il nord e' -z, l'est e' +x: Marina Piccola, Via Pola, punta San Francesco con chiesa e trabucco, Via Ripe sulla falesia, Corso Umberto e i vicoli,
# Chianca Amara, Cattedrale, Via Cimaglia e Piazzetta Petrone, Via Vescovado, Piazza Castello, il castello svevo, la spiaggia. Via Duomo riporta alla marina.
# Inventati: il cancello di Dragut, i tornanti sotto il castello (di la' in realta' c'e' la strada), l'orientamento degli interni.
const VG:={x0=-17,z0=1990.0,w=236,h=1331}
const COSTA:=[[-90,1990],[34,1991],[40,1994.4],[60,1994.4],[72,1998],[80,2005],[98,2009],[116,2018],[130,2027],[150,2030],[168,2026],[184,2030],[191,2039],[184,2050],[166,2050.5],[150,2052],[133,2057.6],[116,2063],[103,2071],[95,2082],[90,2091],[90,2108],[80,2119],[75,2133],[60,2139],[40,2139],[27,2142],[15,2147],[9,2158],[11,2170],[16,2178],[22,2188],[22,2262],[-25,2262],[-42,2268],[-58,2275],[-82,2281],[-120,2286],[-120,1990]]
const RIPA:=[[2150,-25],[2160,-23.5],[2172,-23],[2184,-21.5],[2192,-22.5],[2202,-24],[2214,-24],[2226,-27.5],[2240,-28],[2250,-31],[2257,-35],[2262,-43],[2267,-52],[2273,-66],[2280,-86],[2290,-120]] # piede della falesia sopra la spiaggia: z, x
var K:=[]; var C:=[]; var PC:=PackedVector2Array()
func forme():
	var r:={suolo=ROCCIA}
	# Marina Piccola e Piazza Kennedy
	re(39,60,1996.4,2011,1.4); re(33,40,2005,2009,1.4); di(65,2004.5,6.4,1.1,r); strada([[49,2010,1.4],[47.5,2018,2.0],[47,2024,2.6]],5.4); di(47,2024.5,7.4,2.6)
	# Via Pola, il fortino, Via San Francesco, la punta
	strada([[58,2009,1.4],[67,2012.5,2.4],[79,2014.5,4.2],[94,2018.5,6.0],[108,2028,7.6],[120,2036,8.6]],4.6); di(122.5,2037,6,8.8); strada([[126,2038,8.9],[140,2040,9.4],[151,2041,9.8]],4.4); di(154,2042,6.4,9.8)
	via(159,2040.6,167,2038,4.0,9.8,10.2,r); di(174,2037.4,8.6,10.4,{suolo=ROCCIA,onda=.4}); strada([[178,2043,10.2],[181,2047.4,8.6]],2.8,r); via(181,2047,184.6,2053.6,2.6,8.6,3.4,{passi=22}); di(186,2057,4.0,3.4,{suolo=NIENTE})
	# Via Ripe, a picco sul mare
	strada([[152,2047,9.8],[144,2050,9.8],[130,2054,9.8],[114,2059.4,9.7],[101,2067,9.8],[90,2077,10]],4.4); via(121,2042,122.5,2055,3.0,8.8,9.8)
	# Corso Umberto e i vicoli
	strada([[52,2027,2.8],[62,2036.5,5.4],[73,2048,7.6],[81,2060,9.0],[88,2074,10]],3.9); di(87.5,2077.5,4.6,10)
	strada([[73,2048,7.6],[84,2041,8.0],[96,2032,8.0],[104,2025,7.1]],3.0); strada([[80,2058,8.8],[92,2051,9.0],[104,2045,9.2],[113,2050,9.5],[115,2058,9.7]],3.0); via(96,2032,103,2045,2.8,8.0,9.2)
	strada([[66,2041,6.2],[63,2053,8.6],[59.5,2068,11.0],[57,2084,13.0],[57,2097,14.6]],3.3) # Via Generale Diaz
	via(60.5,2064,80.5,2060,2.8,10.4,9.0)
	# su per Via San Michele alla Chianca Amara
	strada([[85,2080,10],[77,2087,11.4],[71,2095,13.4],[67,2102,14.4]],3.9); di(66.5,2104,6.0,14.4); via(71,2104,78,2105.5,3.8,14.4,14.4); di(81.5,2106.5,5.0,14.4)
	# Cattedrale
	strada([[62,2102,14.5],[55,2099.5,14.9],[49,2101.5,15.4]],3.8); re(40,55,2098.4,2108.6,15.6)
	# Via Cimaglia, Piazzetta Petrone, Via Bacco
	strada([[67.5,2108,14.5],[69.5,2117,15.2],[67,2126,15.8]],3.5); di(65,2130,6.2,15.8); strada([[60,2131.5,15.8],[47,2134,17.0],[33,2131,18.2]],3.6)
	# Via Vescovado, Piazza Castello
	strada([[42,2103,15.6],[35,2106,16.6],[28,2114,17.8],[25,2120,18.3]],3.7); di(22,2127,10.0,18.4)
	# la discesa sotto le mura
	strada([[13,2129,18.4],[5,2132.4,17.4],[-6,2137,15.2],[-13,2146,12.4],[-9,2156,9.8],[1,2163,7.2],[3.4,2172,4.8],[-2.6,2180,3.0],[-5,2187,2.4]],4.4,r); via(10.6,2130,8.4,2131,4.4,18.0,17.8,{porta=14})
	# Via Duomo: dalla Cattedrale alla marina, col cancello in fondo
	strada([[44.5,2099.5,15.6],[41,2090,12.8]],3.3); via(41,2090.6,38.5,2074,3.0,12.8,8.8,{passi=26}); strada([[38.5,2074.6,8.8],[38.5,2062,7.4]],3.2); via(38.5,2062.6,41,2046,3.0,7.4,4.0,{passi=22}); strada([[41,2046.6,4.0],[44,2030,2.7]],3.2); via(42.2,2040,42.6,2038,3.2,3.4,3.2,{porta=16})
	for q in [[52.5,2027.2,.9],[154.6,2042.4,1.0],[63.4,2106.6,1.0],[27.6,2132.4,.9]]: buco_t(q[0],q[1],q[2])
	buco(187.2,189.8,2053.2,2055.4)
	VE.append(["res://strumenti/origine/griglia_vieste.bin",VG,-17.0,30.0,2186.6,2256.0,0.0])
func costa(x:float,z:float)->float: # distanza dalla riva: positiva sulla terra
	var p:=Vector2(x,z); var d:=1e9
	for i in PC.size(): d=minf(d,Geometry2D.get_closest_point_to_segment(p,PC[i],PC[(i+1)%PC.size()]).distance_to(p))
	return d if Geometry2D.is_point_in_polygon(p,PC) else -d
func ripa(z:float)->float:
	for i in RIPA.size()-1: if z<RIPA[i+1][0]: return lerpf(RIPA[i][1],RIPA[i+1][1],clampf((z-RIPA[i][0])/(RIPA[i+1][0]-RIPA[i][0]),0,1))
	return -130.0
func colore_gradino()->Color: return caso(C)
func colore_roccia(p:Vector3,n:Vector3)->Color:
	var k:=col(0xcfc8b6).lerp(col(0xb2a992),clampf(no.get_noise_2d(p.x*5,p.z*5+p.y*4)+.5,0,1)); if n.y<.7 and fposmod(p.y+no.get_noise_2d(p.x,p.z)*2,2.4)<.5: k=k.darkened(.14)
	if p.y<1.0: k=k.lerp(col(0x5e6a58),smoothstep(1.0,-1.2,p.y)*.7)
	if n.y>.82 and p.y>1.8: k=k.lerp(col(0x8c8a56),.75)
	return k
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var h:float=f[1]-.14+no.get_noise_2d(x*2,z*2)*.7*smoothstep(1.5,8,f[0]); var c:=costa(x,z)+no.get_noise_2d(x*4,z*4)*1.1
	if z>2168: h=lerpf(h,2.0+smoothstep(0,-26,x)*6.0,smoothstep(2168,2186,z)*smoothstep(.5,4,f[0]))
	if z>2152: # la falesia sopra la spiaggia: sale a strapiombo e il paese continua li' in cima
		var e:=x-ripa(z)+no.get_noise_2d(x*5,z*7)*2.4; var alto:=14.5+smoothstep(-3,-30,e)*5.0+no.get_noise_2d(x*2,z*2)*1.2; h=lerpf(h,lerpf(h if z<2186 else .6,alto,smoothstep(.6,-3.4,e)),smoothstep(2152,2170,z))
	var l:=lerpf(5.5,2.6,smoothstep(2.0,6.0,h)); return lerpf(-6.0+no.get_noise_2d(x*3,z*3)*1.5,h,smoothstep(-l,.6,c))
func scoperto(x:float,z:float)->bool: return z>2189 and x>ripa(z)+3.0
func riparo(x:float,z:float,y:float)->Dictionary:
	if z>2182 or y<1.7 and x>58 or Vector2(x-186,z-2057).length()<6.5: return {}
	if x>164 and z<2052: return {tipo="sassi",h=.6,k=[col(0xe6e1d2),col(0xcfc9b8)],dove="roccia"} if costa(x,z)<7 else {}
	if z>2134 and x<8: return {tipo="secco",h=.75,k=[col(0xe0d8c4),col(0xcac0a8),col(0xd4cbb6)]}
	return {h=.95,k=K}
# ---- pezzi ----
func casa_v(T:Transform3D,w:float,h:float,d:float): casa_piana(T,w,h,d,K,C)
func casa_f(x:float,y:float,z:float,w:float,h:float,d:float): casa_giro(Transform3D(Basis(Vector3.UP,rng.randf_range(-.12,.12)),Vector3(x,y,z+d/2)),w,h,d,K,C) # in seconda fila
func sopra_spiaggia(): # le case in cima alla falesia, che guardano il Pizzomunno: tre file che salgono
	var L:=[]; var z:=2163.0
	while z<2279: L.append(Vector2(ripa(z),z)); z+=.5
	for fila in 3:
		var s:=1.0; var via_:=0.0; var w:=5.6
		for i in range(1,L.size()-1):
			s+=L[i].distance_to(L[i-1])
			if s<via_+w/2: continue
			var t:Vector2=(L[mini(i+5,L.size()-1)]-L[maxi(i-5,0)]).normalized(); var n:=Vector2(t.y,-t.x); if n.x<0: n=-n
			var p:Vector2=L[i]-n*(5.2+fila*7.4); via_=s+w/2+(.15 if rng.randf()<.8 else 1.6); w=rng.randf_range(4.8,6.4); if p.x<-108: continue
			var y:=minf(quota(p.x,p.y),quota(p.x-n.x*5,p.y-n.y*5))
			var T:=muro(p.x,y,p.y,n); var h:=rng.randf_range(4.6,7.6)+fila*.7; if fila<2: casa_piana(T,w,h,6.2,K,C)
			else: casa_giro(T,w,h,6.2,K,C)
	for i in 34: # muretto sul ciglio, fichi d'india e capperi
		var q:Vector2=L[int(i*L.size()/34.0)]; if q.x<-90: continue
		fico_d_india(q.x-4.0,quota(q.x-4.0,q.y)-.1,q.y,rng.randf_range(.5,1.0)) if i%3==0 else ciuffo(q.x-rng.randf_range(.8,2.6),q.y)
func ciuffo(x:float,z:float): # cappero che pende dalla roccia
	var g:=P("sfondo",x,z); for i in 5: g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*1.3,0)).scaled_local(Vector3(.6,.35,.6)*rng.randf_range(.6,1.2)),Vector3(x+rng.randf_range(-.8,.8),quota(x,z)-.1-i*.18,z+rng.randf_range(-.9,.9))),col([0x5f6e3e,0x6f7a48,0x54633a][i%3]),1,.35,i)
func sporgenze(): # banchi di calcare che escono dalle pareti a picco
	var n:=0
	for i in 26000:
		var x:=rng.randf_range(-100,120); var z:=rng.randf_range(2050,2280); if x<20 and z<2136: continue
		var y:=quota(x,z); if y<.5 or y>18 or ds(x,z)>-2.4 or z>2189 and x>ripa(z)+2: continue
		var gx:=quota(x+.6,z)-quota(x-.6,z); var gz:=quota(x,z+.6)-quota(x,z-.6); if gx*gx+gz*gz<5.5: continue
		var g:=P("roccia",x,z); var a:=atan2(gz,gx); var m:=rng.randf_range(.8,1.7); var v:=Vector3(gx,0,gz).normalized()*m*.55; g.sasso(Transform3D(Basis(Vector3.UP,-a+PI/2+rng.randf_range(-.3,.3)).scaled_local(Vector3(m*1.5,m*rng.randf_range(.8,1.3),m*.95)),Vector3(x,y-m*.25,z)+v),colore_roccia(Vector3(x,y,z),Vector3.RIGHT),1,.28,i); n+=1
		if n>620: break
	print("banchi ",n)
func riempi(): # il paese fra una via e l'altra, e quello nuovo verso ponente
	var n:=0; var z:=1998.0
	while z<2140:
		var x:=-58.0
		while x<128:
			var px:=x+rng.randf_range(-1,1); var pz:=z+rng.randf_range(-1,1); var T:=Transform3D(Basis(),Vector3(px,0,pz+2.8)); x+=6.6
			if costa(px,pz)<5.0 or not libera(T,5.6,5.6) or px<14 and pz>2096: continue
			segna(T,5.8,5.8); casa_f(px,quota(px,pz),pz,rng.randf_range(4.8,5.6),rng.randf_range(4.5,8.5),rng.randf_range(4.8,5.6)); n+=1
		z+=6.6
	print("seconda fila ",n)
func arcata(ax:float,az:float,n:Vector2,w:float): # il mignale: una stanza a cavallo del vicolo
	var h:=4.4+.59*w; var y:=qs(ax,az); var g:=P("mondo",ax,az); var T:=muro(ax,y,az,n.normalized()); var k:Color=caso(K); arco(g,T,w+1.6,h,w,2.5,.6,3.0,k); st(g,T,0,h+.1,0,w+1.8,.2,3.2,C[0]); for s in [-1,1]: ghiera(g,T,w+.1,2.5,.6,.14,C[1],s*1.52); st(g,T,0,h-.85,s*1.52,.7,.9,.08,SC)
func merlata(ax:float,az:float,bx:float,bz:float,y0:float,y1:float,s:float): # cortina a scarpa coi merli
	var g:=P("mondo",(ax+bx)/2,(az+bz)/2); var d:=Vector2(bx-ax,bz-az); var l:=d.length(); var T:=muro((ax+bx)/2,y0,(az+bz)/2,Vector2(d.y,-d.x)/l); g.scatola(T*Transform3D(Basis(),Vector3(0,(y1-y0)/2-3,0)),Vector3(l+s,y1-y0+6,s),caso(C),{},.9); st(g,T,0,y1-y0-.9,0,l+s+.2,.3,s+.3,K[0])
	var m:=int(l/.9); for i in m: for f in [-1,1]: st(g,T,-l/2+(i+.5)*l/m,y1-y0-1.25,f*(s/2+.12),.32,.45,.34,K[1]) # beccatelli
	for f in [-1,1]: trave(g,T*Vector3(-l/2,3.2,f*(s*.5+.1)),T*Vector3(l/2,3.2,f*(s*.5+.1)),.22,K[0],7); for i in int(l/4.2): var x:=-l/2+2.6+i*4.2; st(g,T,x,5.6,f*(s*.5+.02),.22,1.5,.1,SC); st(g,T,x,5.6,f*(s*.5+.02),.6,.22,.1,SC); st(g,T,x,6.5,f*(s*.5+.05),.7,.2,.16,K[0])
	var n:=int(l/1.8); for i in n+1: st(g,T,-l/2+i*l/n,y1-y0+.5,0,1.0,1.1,s*.8,caso(C))
	for i in n+1: var p:=T*Vector3(-l/2+i*l/n,0,0); occupa(p.x,p.z,s*.7)
func castello(): # svevo-aragonese: un triangolo coi bastioni a punta di lancia, a strapiombo sulla spiaggia
	var y:=17.0; var V:=[Vector2(9,2121),Vector2(-9,2128),Vector2(-6,2102)]; occupa_r(-12,9,2100,2120)
	for i in 3: var a:Vector2=V[i]; var b:Vector2=V[(i+1)%3]; merlata(a.x,a.y,b.x,b.y,y,y+9.5,2.2)
	var ce:=Vector2(-2,2117); for v in V: # bastione lanceolato
		var d:Vector2=(v-ce).normalized(); var t:=d.orthogonal(); var g:=P("mondo",v.x,v.y); var B:=[v+d*4.6,v+t*3.6,v-d*2.6,v-t*3.6]
		for i in 4: var a:Vector2=B[i]; var b:Vector2=B[(i+1)%4]; var a2:Vector2=v+(a-v)*.86; var b2:Vector2=v+(b-v)*.86; quad(g,Vector3(b.x,y-6,b.y),Vector3(a.x,y-6,a.y),Vector3(a2.x,y+10.4,a2.y),Vector3(b2.x,y+10.4,b2.y),caso(C))
		var q:=B.map(func(p): var o:Vector2=v+(p-v)*.86; return Vector3(o.x,y+10.4,o.y)); quad(g,q[0],q[3],q[2],q[1],C[1]); occupa(v.x,v.y,3.4)
		for i in 4: # cordone, parapetto coi merli, feritoie, cantonali
			var a:Vector2=B[i]; var b:Vector2=B[(i+1)%4]; var e:=func(p:Vector2,yy): var o:Vector2=v+(p-v)*lerpf(1.0,.86,(yy+6)/16.4); return Vector3(o.x,y+yy,o.y)
			trave(g,e.call(a,3.4),e.call(b,3.4),.26,K[0],7); trave(g,e.call(a,9.6),e.call(b,9.6),.2,K[0],7); var l:=a.distance_to(b)*.86; var U:=muro((q[i].x+q[(i+1)%4].x)/2,y+10.4,(q[i].z+q[(i+1)%4].z)/2,Vector2(b.y-a.y,a.x-b.x).normalized()); st(g,U,0,.45,0,l,.9,.6,caso(C)); st(g,U,0,.95,0,l+.1,.12,.75,K[0]); for k in 3: st(g,U,(k-1)*l*.36,1.35,0,l*.2,.8,.6,caso(C))
			for f in 9: var c:Vector3=e.call(a,-3.6+f*1.4); st(g,Transform3D(Basis(Vector3.UP,atan2(d.x,d.y)),c),0,0,0,.75 if f%2 else .5,.7,.75 if f%2 else .5,C[f%3])
			var w:Vector3=(e.call(a,6.0)+e.call(b,6.0))/2; st(g,Transform3D(U.basis,w),0,0,.0,.24,1.5,.3,SC); st(g,Transform3D(U.basis,w),0,.95,.05,.7,.2,.3,K[0])
	var g2:=P("mondo",0,2117); sc(g2,-6,4,12,30,2110,2119,K[1]); sc(g2,-6.2,4.2,30,30.4,2109.8,2119.2,C[0]); sc(g2,-6.15,4.15,25.6,25.85,2109.85,2119.15,C[0]); for i in 12: sc(g2,-5.95+i*.85,-5.5+i*.85,30.4,31.2,2118.7,2119.2,C[i%3]); sc(g2,-5.95+i*.85,-5.5+i*.85,30.4,31.2,2109.8,2110.3,C[i%3])
	for i in 4: infisso(muro(-4.6+i*2.6,26.4,2119,Vector2(0,1)),.85,1.5,C); infisso(muro(-4.6+i*2.6,26.4,2110,Vector2(0,-1)),.85,1.5,C); if i<3: infisso(muro(4,26.4,2111.6+i*2.8,Vector2(1,0)),.85,1.5,C); infisso(muro(-6,26.4,2111.6+i*2.8,Vector2(-1,0)),.85,1.5,C)
	trave(P("legno",0,2115),Vector3(-1,30,2115),Vector3(-1,36,2115),.07,LEG[0]); quad(P("tela",0,2115),Vector3(-1,35.8,2115),Vector3(2.6,35.5,2115.4),Vector3(2.4,33.6,2115.3),Vector3(-1,33.8,2115),col(0x8a2a22))
func porta_dragut(): # la porta della spiaggia
	var T:=muro(9.5,17.9,2130.5,Vector2(-.91,.41).normalized()); var g:=P("mondo",9.5,2130.5); arco(g,T,9.0,6.4,4.0,2.7,.55,1.8,C[0]); for s in [-1,1]: ghiera(g,T,4.2,2.7,.55,.2,K[0],s*.95); fiaccola(T*Vector3(s*3.0,2.6,-.95),-T.basis.z); var p:=T*Vector3(s*3.6,0,0); occupa(p.x,p.z,1.3)
	for i in 6: st(g,T,-4.0+i*1.6,6.9,0,.9,1.0,1.6,caso(C))
func cattedrale(): # facciata, tre navate, campanile barocco
	var x:=47.5; var z:=2109.6; var y:=15.6; var g:=P("mondo",x,z); var T:=muro(x,y,z,Vector2(0,-1)); occupa_r(39.5,56,2109.4,2127)
	sc(g,x-3.6,x+3.6,y-5,y+9.4,z,z+17,K[0]); for s in [-1,1]: sc(g,x+s*5.6-2,x+s*5.6+2,y-5,y+5.8,z+.4,z+16.6,K[1]); st(g,T,s*5.6,5.95,-.6,4.3,.3,1.2,C[0]); st(g,T,s*3.6,4.4,.1,.5,9.6,.5,C[1]); st(g,T,s*5.6,2.9,.02,.8,1.6,.1,SC)
	for s in [-1,1]: quad(g,Vector3(x,y+11.4,z-.2),Vector3(x,y+11.4,z+17.2),Vector3(x+s*4.0,y+9.2,z+17.2),Vector3(x+s*4.0,y+9.2,z-.2),col(0xb5644a))
	g.tri(Vector3(x-3.6,y+9.4,z),Vector3(x,y+11.2,z),Vector3(x+3.6,y+9.4,z),K[0]); st(g,T,0,9.3,.12,7.6,.3,.5,C[0]); rosone(g,T,7.0,1.0,C[0]); st(P("legno",x,z),T,0,1.7,.04,2.0,3.4,.14,LEG[1]); ghiera(g,T,2.3,2.5,.5,.24,C[1],.1); st(g,T,0,4.5,.25,3.4,.3,.7,C[0]); st(g,T,0,.1,.7,3.6,.24,1.4,C[2])
	var u:=57.6; var v:=2112.4 # campanile
	occupa_r(55.2,60,2109.8,2115); sc(g,u-2.1,u+2.1,y-5,y+12,v-2.1,v+2.1,K[0]); sc(g,u-2.4,u+2.4,y+11.8,y+12.3,v-2.4,v+2.4,C[0]); sc(g,u-1.8,u+1.8,y+12.3,y+17,v-1.8,v+1.8,K[1]); sc(g,u-2.1,u+2.1,y+17,y+17.4,v-2.1,v+2.1,C[0]); tondo(g,u,v,y+17.4,y+20.2,1.35,1.3,K[0],8); tondo(g,u,v,y+20.2,y+20.5,1.6,1.6,C[0],8)
	g.tubo([[0.0,1.3],[.8,1.45],[1.7,1.0],[2.4,.45],[3.4,.2],[4.4,.03]].map(func(q): return [Vector3(u,y+20.5+q[0],v),Vector3(0,0,q[1]),Vector3(q[1],0,0),col(0x5d7f86)]),10)
	for a in 4: var n:=Vector2(sin(a*PI/2),cos(a*PI/2)); var Q:=muro(u+n.x*1.82,y+12.3,v+n.y*1.82,n); st(g,Q,0,2.1,0,1.3,2.6,.08,SC); ghiera(g,Q,1.4,2.0,.5,.14,C[0],.04); st(g,muro(u+n.x*2.12,y,v+n.y*2.12,n),0,8.5,0,.6,1.4,.08,SC)
	fiaccola(T*Vector3(-2.2,2.9,.1),T.basis.z); fiaccola(T*Vector3(2.2,2.9,.1),T.basis.z)
func san_francesco(): # la chiesa e il convento sulla punta
	var x:=154.0; var z:=2034.4; var y:=9.8; var g:=P("mondo",x,z); var T:=muro(x,y,z+.6,Vector2(0,1)); occupa_r(142,163,2027,2035); sc(g,x-4,x+4,y-6,y+7.4,2027.5,z+.6,K[0]); st(g,T,0,7.5,.05,8.3,.35,.5,C[0]); st(g,T,0,8.4,-.2,2.2,1.7,.6,K[0]); st(g,T,0,8.5,.0,.9,1.1,.7,SC); g.cono(T*Transform3D(Basis(),Vector3(0,8.2,-.1)),.3,.14,.5,col(0x7a6234),8)
	ghiera(g,T,1.9,2.4,.5,.22,C[0],.06); st(P("legno",x,z),T,0,1.5,.03,1.8,3.0,.12,LEG[0]); rosone(g,T,5.3,.75,C[0],8); st(g,T,0,3.95,.2,2.8,.24,.5,C[1]); sc(g,x-12,x-4,y-6,y+5.4,2028,2034,K[1]); sc(g,x-12.2,x-4,y+5.4,y+5.7,2027.8,2034.2,C[0]); sc(g,x+4,x+9,y-6,y+4.4,2028,2034.4,K[2]); for i in 4: st(g,muro(x-11+i*2.1,y,2034.02,Vector2(0,1)),0,3.2,0,.8,1.2,.08,SC)
	var a:=muro(154.6,9.8,2042.4,Vector2(0,1)); tondo(g,154.6,2042.4,9.6,10.2,.95,.85,C[1],8); tondo(g,154.6,2042.4,10.2,12.6,.2,.15,K[0],8); st(g,a,0,3.3,0,.12,1.0,.12,FE); st(g,a,0,3.45,0,.6,.12,.12,FE)
func trabucco(): # tavolato sull'acqua, antenne, la rete
	var x:=186.0; var z:=2057.0; var y:=3.4; var L:=P("legno",x,z); for i in 17: sc(L,x-4.2+i*.52,x-3.72+i*.52,y-.1,y+.02,z-4.2+absf(i-8)*.16,z+4.2-absf(i-8)*.16,LEG[i%3])
	for q in [[-3.4,-2.4],[3.4,-2.4],[-3.4,2.6],[3.4,2.6],[0,3.6],[0,-3.4]]: trave(L,Vector3(x+q[0]*1.15,-5,z+q[1]*1.15),Vector3(x+q[0],y,z+q[1]),.13,LEG[1],6)
	for s in [-1,1]: trave(L,Vector3(x+s*3.4,y,z-2.4),Vector3(x+s*3.4,y+1.0,z-2.4),.05,LEG[0]); trave(L,Vector3(x+s*4.0,-3,z),Vector3(x,y-.2,z+s*3),.08,LEG[2])
	sc(L,x+1.4,x+3.6,y,y+2.3,z-3.6,z-1.8,LEG[2]); quad(L,Vector3(x+1.1,y+2.7,z-3.9),Vector3(x+3.9,y+2.2,z-3.9),Vector3(x+3.9,y+2.2,z-1.5),Vector3(x+1.1,y+2.7,z-1.5),LEG[1]); occupa(x+2.5,z-2.7,1.4)
	var pu:=[]; for e in [[Vector3(x-1.4,y,z+2),Vector3(x-13,y+8,z+17)],[Vector3(x+.6,y,z+2.4),Vector3(x+2,y+9.4,z+20)],[Vector3(x+2.4,y,z+1.6),Vector3(x+16,y+8,z+14)]]: trave(L,e[0],e[1],.12,LEG[0],6); pu.append(e[1]); trave(L,e[0].lerp(e[1],.55),Vector3(x+.4,y+7.2,z),.02,FE,3)
	trave(L,Vector3(x+.4,y-1,z),Vector3(x+.4,y+7.4,z),.13,LEG[0],6); var ce:=Vector3(x+1.5,.4,z+13)
	for i in 3: for u in 6: var p:Vector3=pu[i].lerp(pu[(i+1)%3],u/6.0); trave(L,p,p.lerp(ce,.55)-Vector3.UP*2.4,.016,col(0x506064),3); trave(L,p.lerp(ce,.55)-Vector3.UP*2.4,ce,.016,col(0x506064),3)
	lanterna(Vector3(x+1.6,y+1.7,z-1.75),Vector3(0,0,1))
func faro(): # Sant'Eufemia, sullo scoglio davanti al porto
	var f:=Vector3(140,0,1958); var g:=P("roccia",f.x,f.z); for i in 16: g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3.ONE*rng.randf_range(3.0,6.5)),f+Vector3(rng.randf_range(-14,14),rng.randf_range(-2.6,-.4),rng.randf_range(-9,9))),col(0xd8d2c2),1,.3,i)
	var m:=P("mondo",f.x,f.z); sc(m,f.x-5,f.x+5,1,6.6,f.z-4,f.z+4,K[0]); sc(m,f.x-5.2,f.x+5.2,6.6,6.9,f.z-4.2,f.z+4.2,C[0]); tondo(m,f.x,f.z,6,25,1.9,1.3,K[0],10); tondo(m,f.x,f.z,25,25.6,2.0,2.0,C[0],10); tondo(P("luce",f.x,f.z),f.x,f.z,25.6,27.4,.8,.8,col(0xffd890),8); m.cono(Transform3D(Basis(),f+Vector3.UP*27.4),1.1,.05,1.5,col(0x8a3b22),10)
func marina():
	for q in [[63.4,1.05,2002.4,.6,0,.18],[67.6,1.0,2006.6,2.2,2,-.2],[70.0,.9,2002.0,1.4,1,.15]]: barca(q[0],q[1],q[2],q[3],TINTE[q[4]],1.05,q[5]); occupa(q[0],q[2],1.5)
	for q in [[52,1988.0,0],[45,1986.0,3]]: barca(q[0],-.55,q[1],1.4,TINTE[q[2]],1.1)
	var g:=P("mondo",50,1996); sc(g,38.5,60,-6,1.36,1993.6,1996.8,C[1]); for i in 6: tondo(g,41+i*3.6,1994.9,1.3,1.9,.22,.18,K[1],8)
	for q in [[41.2,1999.6],[41.0,2000.8],[58.4,1998.6]]: anfora(q[0],1.4,q[1],.9)
	for i in 5: var L:=P("legno",56+i*2,2008); var a:=Vector3(61.0+i*1.7,1.0,2009.6-i*.2); trave(L,a,a+Vector3.UP*2.4,.05,LEG[1]); if i<4: for e in 4: trave(L,a+Vector3.UP*(2.2-e*.5),a+Vector3(1.7,2.0-e*.5,-.2),.012,col(0x506064),3) # le reti ad asciugare
	tondo(P("mondo",52,2027),52.5,2027.2,2.4,3.0,.9,.8,C[0],8); tondo(P("mondo",52,2027),52.5,2027.2,3.0,5.4,.22,.17,K[0],8); lanterna(Vector3(52.5,5.0,2026.95),Vector3(0,0,-1))
	for s in 2: # le scogliere davanti all'insenatura
		for i in 16: var u:=i/15.0; var p:=Vector2(104,2098).lerp(Vector2(118,2084),u) if s==0 else Vector2(122,2080).lerp(Vector2(136,2068),u); P("roccia",p.x,p.y).sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,s)).scaled_local(Vector3(1.6,1.2,1.5)*rng.randf_range(.8,1.3)),Vector3(p.x+rng.randf_range(-1,1),-.1,p.y+rng.randf_range(-1,1))),col(0xb4ae9e),1,.25,i)
	for i in 30: var u:=i/29.0; var p:=Vector2(80,2002.6).lerp(Vector2(128,2024.6),u)+Vector2(0,sin(u*3)*-2); P("roccia",p.x,p.y).sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(1.5,1.1,1.4)*rng.randf_range(.7,1.3)),Vector3(p.x,-.1,p.y)),col(0xc4beac),1,.25,i) # massi sotto Via Pola
func chianca(): # la pietra amara
	var g:=P("mondo",66,2104); var T:=Transform3D(Basis(Vector3.UP,.4),Vector3(63.4,14.4,2106.6)); st(g,T,0,.15,0,1.9,.5,1.5,K[2]); st(g,T,0,.55,0,1.5,.35,1.2,col(0xbfb6a2)); g.sasso(T*Transform3D(Basis().scaled(Vector3(.7,.16,.55)),Vector3(0,.78,0)),col(0xd8d0bc),1,.12,2); for i in 3: P("luce",63,2106).cono(T*Transform3D(Basis(),Vector3(-.6+i*.6,.75,.5)),.04,.03,.22,col(0xffd080),5)
	for q in [[85.6,2104.4],[86.2,2107.4]]: # gli anelli con le catene delle sirene
		tondo(g,q[0],q[1],14.3,15.0,.24,.2,C[1],8); var L:=P("legno",q[0],q[1]); for i in 7: L.cono(Transform3D(Basis.from_euler(Vector3(1.2+i%2,i*.7,0)),Vector3(q[0]-.3-i*.2,14.46+.5*maxf(0,1-i*.4),q[1]+.1*sin(i*2.0))),.07,.07,.14,FE,6)
	lume(Vector3(63.4,16.2,2106.0),5.5,1.6); pozzo(27.6,18.4,2132.4)
func _init():
	var t0:=Time.get_ticks_msec(); for q in COSTA: PC.append(Vector2(q[0],q[1]))
	comincia("vieste",-22.0,1985.0,1080,1356); K=[col(0xe4ddce),col(0xd8d0bd),col(0xeae4d6),col(0xcfc6b2)]; C=[col(0xcfc4aa),col(0xbdb196),col(0xdad0b8)]
	forme(); griglia(); if OS.get_cmdline_user_args().has("griglia"): quit(); return
	mat_di.roccia=mat("terra","roccia_vieste",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),mare=0.0,scala=.16,forza=.95})
	castello(); porta_dragut(); cattedrale(); san_francesco(); trabucco(); faro(); marina(); chianca()
	for q in [[36.4,2007,1,0,4.0],[69.5,2044.4,1,1,3.9],[84,2041,1.3,-.8,3.0],[62.2,2057,-.3,1,3.3],[58.2,2076,-.2,1,3.3],[86,2054.5,1.6,-.9,3.0],[100,2040,.5,1,2.8],[121.7,2048.5,.1,1,3.0],[76.6,2087.4,-.8,.75,3.9],[69,2115,.2,1,3.5],[53,2132.8,-1,.2,3.6],[36,2105.6,-1,.5,3.7],[38.5,2068,0,1,3.2],[70.5,2062,1,-.2,2.8]]: arcata(q[0],q[1],Vector2(q[2],q[3]),q[4]+.4)
	var vu:=func(x,z,y):
		var n:=gradiente(x,z); if costa(x-n.x*5.5,z-n.y*5.5)<1.2 or y<1.6 and z<2000 or z>2136 or x>163 or x<12 and z>2098: return []
		return [4.4,6.6] if y<4 else [5.4,9.4]
	schiera(vu,casa_v); riempi(); sopra_spiaggia(); sporgenze(); ripari(); pavimenti(); terreno(-118,196.4,1988,2288,1.8,mat_di.roccia,colore_roccia)
	for q in [[61.4,2058,65.4,2059],[56,2088,60,2088.5],[76,2050,72.4,2053.4],[88,2036,91,2039]]: var y:=qs((q[0]+q[2])/2,(q[1]+q[3])/2)+5.2; panni(Vector3(q[0],y,q[1]),Vector3(q[2],y+.3,q[3]))
	fico_d_india(168,qs(168,2041)+.1,2044.5,1.0); fico_d_india(-16.6,12.2,2147,1.2); fico_d_india(7.4,7.0,2164,1.0)
	prato(-45,192,2026,2188,7000,func(x,z):
		var c:=costa(x,z); var y:=quota(x,z); var d:=ds(x,z); if c<1.0 or y<1.6 or d>-.7 and x<150 or z>2050 and z<2134 and x>20 or x>20 and x<150 or not fuori_mappa(x,z) and occ[_i(x,z)]: return []
		return [.7,_qt(x,z,1.8) if d<-.4 else qs(x,z)],.03)
	focare([[11,46.0,1.4,2003.0],[12,2.6,1.5,2207.0,0]],[["N4",0,3.2,2216.5,7.6]]); mare(60,2100,520,0)
	var sp:Node3D=load("res://scene/spiaggia.tscn").instantiate(); sp.position.z=2200; nodo(R,sp,"Spiaggia"); R.set_editable_instance(sp,true); for n in ["Faro","LuceFaro","Falesia","Vieste","Finestre"]: sp.get_node(n).visible=false # il faro sta davanti al porto; falesia e case sopra la spiaggia le fa questo script
	sp.get_node("Falesia/Corpo/Forma").disabled=true
	finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
