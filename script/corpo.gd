class_name Corpo
# Corpi low poly con pelle vera: anelli attorno alle ossa dello scheletro, pesati alle giunture.
# Un corpo di base con proporzioni e colori diversi, piu' vesti, copricapi e segni di ogni personaggio.
# Alfa 0 nel colore = parte accesa (occhi); K = robustezza; g/c numeri; pietra = grana della roccia
const B:={ # cam camicia, gil busto, fas fascia, cal calzoni, sti scarpe, pel pelle, cin polsi
 brigante={cam=0xe6dfd0,gil=0x30201f,fas=0x9c1f1a,cal=0x2a2631,sti=0x19120f,pel=0xb27a58,cin=0x5a3a22,gonf=1.22},
 pietra={cam=0xd5cdb8,gil=0xcbc2aa,fas=0xb8ab8e,cal=0xc0b498,sti=0xb0a386,pel=0xd9d2c1,cin=0xa39a86,K=1.13,pietra=1,occhi=Color(1.7,.75,.25)},
 pizzomunno={cam=0xe2d8c2,gil=0xd6cab0,fas=0xc4b592,cal=0xcdbf9f,sti=0xb8a888,pel=0xe9e0cd,cin=0xa89878,K=1.22,pietra=1,occhi=Color(.35,1.6,2.0)},
 contadino={cam=0xa58c6a,gil=0x8d7455,fas=0x4a3428,cal=0x5d5348,sti=0x4a392e,pel=0x5f4a3e,cin=0x5f4a3e,K=.9,magro=1,occhi=Color(1.7,.85,.3)},
 pescatore={cam=0xd8d0be,gil=0xd8d0be,fas=0xa52c20,cal=0x35414f,sti=0x5e4a3e,pel=0x6f7d72,cin=0x6f7d72,K=.97,occhi=Color(.45,1.5,1.9)},
 galeotto={cam=0x776d5f,gil=0x7c7264,fas=0x4a4038,cal=0x5e564b,sti=0x4a4038,pel=0xa99c86,cin=0x3a3734,K=.95,magro=1,occhi=Color(1.8,.9,.25)},
 frate={cam=0x4a3526,gil=0x4a3526,fas=0xcabd9e,cal=0x3a281c,sti=0x2a1c14,pel=0xb5a88f,cin=0x3a281c,K=1.0,gonf=1.45,occhi=Color(.4,1.5,1.9)},
 schermidore={cam=0xeee8dc,gil=0xeee8dc,fas=0xb8241a,cal=0x241f2a,sti=0x17121a,pel=0x9c7a5e,cin=0x9c7a5e,K=.95,gonf=1.2,occhi=Color(1.9,.4,.2)},
 fantoccio={cam=0x54708a,gil=0xe9dcc8,fas=0xc99a45,cal=0x54708a,sti=0xd9cbb4,pel=0xeee4d2,cin=0xc99a45,K=1.02,pietra=1,occhi=Color(1.9,.25,.12)},
 bandista={cam=0x27304d,gil=0x27304d,fas=0xd0a24a,cal=0x1f2740,sti=0x14101a,pel=0xd6c4ae,cin=0xd0a24a,K=1.42,pancia=1,occhi=Color(1.8,1.3,.4)},
 musiva={cam=0xddcfae,gil=0xd2c29c,fas=0xc98a34,cal=0x8f2f1f,sti=0x2c2a30,pel=0xe2d6b8,cin=0xc98a34,K=1.08,pietra=1,occhi=Color(1.6,.9,.3)},
 elefante={cam=0x85827c,gil=0x8d8a84,fas=0xc98a34,cal=0x7b7872,sti=0x6d6a66,pel=0x8d8a84,cin=0xc98a34,K=1.62,pancia=1,pietra=1,occhi=Color(1.9,1.1,.35)},
 sirena={cam=0xb3c4ba,gil=0x5d8f8c,fas=0x2c5f64,cal=0x2f6f70,sti=0x26585c,pel=0xb3c4ba,cin=0x6f7476,K=.88,donna=1,occhi=Color(.4,1.6,1.9)},
 cristalda={cam=0xe6cdb8,gil=0x6fa8a2,fas=0x3f8580,cal=0x3f8580,sti=0xe6cdb8,pel=0xe6cdb8,cin=0x9a6a5c,K=.86,donna=1},
 dama={cam=0xe6ddca,gil=0xd9cdb4,fas=0xe0a83a,cal=0xc9bda6,sti=0xc9bda6,pel=0xd9d4ca,cin=0xe0a83a,K=.95,donna=1,gonf=1.25,occhi=Color(.45,1.6,2.0)},
 paladino={cam=0x7a2430,gil=0xb9a878,fas=0x8a2a22,cal=0x6a4a34,sti=0x8f8a70,pel=0xc98f62,cin=0xb9a878,K=1.0,pietra=1,occhi=Color(.55,1.0,1.25)},
 puparo={cam=0xd8cdb4,gil=0x3b2a24,fas=0x7a2430,cal=0x3a342e,sti=0x1f1713,pel=0xb98460,cin=0xb98460,K=1.0,gonf=1.1},
 cavaliere={cam=0xd9c8b0,gil=0xe6d6c0,fas=0xc99a45,cal=0xb8a28a,sti=0xa8937c,pel=0xe6d6c0,cin=0xc99a45,K=1.36,pietra=1,occhi=Color(2.0,.85,.3)},
 tarantata={cam=0xf1ebe0,gil=0xf1ebe0,fas=0xb3261e,cal=0xd8cbb8,sti=0xc9a58c,pel=0xd0a98c,cin=0xb3261e,K=.84,donna=1,occhi=Color(2.0,.25,.12)},
 leucasia={cam=0xe9efe9,gil=0x3f8f8a,fas=0x2c6b70,cal=0x3f8f8a,sti=0x2c6b70,pel=0xe6ede6,cin=0xc08a3a,K=.95,donna=1,occhi=Color(.4,1.8,2.2)},
 mena={cam=0x2a2630,gil=0x2a2630,fas=0x4a4452,cal=0x242028,sti=0x17131a,pel=0xc69a7c,cin=0xc69a7c,K=.9,donna=1},
 folletto={cam=0xeee6d4,gil=0xeee6d4,fas=0xeee6d4,cal=0xd9a480,sti=0x4e3218,pel=0xe0ac88,cin=0xeee6d4,K=1.3,pancia=1,gonf=1.15,bimbo=1},
 scalzo={cam=0xeee6d4,gil=0xeee6d4,fas=0xeee6d4,cal=0xd9a480,sti=0x4e3218,pel=0xe0ac88,cin=0xeee6d4,K=1.3,pancia=1,gonf=1.15,bimbo=1},
 scazzamurill={cam=0xeee6d4,gil=0xeee6d4,fas=0xeee6d4,cal=0xd9a480,sti=0x4e3218,pel=0xe0ac88,cin=0xeee6d4,K=1.3,pancia=1,gonf=1.15,bimbo=1,occhi=Color(2.4,.55,.2)},
 masciara={cam=0x241d2c,gil=0x241d2c,fas=0x4a2030,cal=0x1e1926,sti=0x15111a,pel=0xc99e82,cin=0xc99e82,K=.88,donna=1,occhi=Color(.7,1.5,.4)},
 pellegrino={cam=0x6e5b46,gil=0x5d4b39,fas=0xb9a67e,cal=0x4d4034,sti=0x3a2c20,pel=0x9a8c7a,cin=0x5d4b39,K=.98,gonf=1.3,occhi=Color(1.7,1.1,.4)},
 longobardo={cam=0x7a3a2a,gil=0x767a7c,fas=0x4a3222,cal=0x5a4a38,sti=0x33261c,pel=0xa99c8a,cin=0x4a3222,K=1.14,occhi=Color(.5,1.4,1.9)},
 gargano={cam=0x8a2f22,gil=0x6d4a2c,fas=0xc99a45,cal=0x4a3626,sti=0x2a1c14,pel=0xb08a6c,cin=0xc99a45,K=1.26,pancia=1,occhi=Color(1.0,2.0,.4)},
 berta={cam=0xb9b4a6,gil=0xd9d6cc,fas=0x5a4a3a,cal=0x6e6a62,sti=0xb87a3a,pel=0xb8a08a,cin=0xa8743a,K=.98,gonf=1.1,occhi=Color(1.7,1.5,.7)},
 decollato={cam=0x8d8674,gil=0x97907c,fas=0x4a4038,cal=0x6a6250,sti=0x3a3028,pel=0x9fa394,cin=0x3a3734,K=1.06},
 diomede={cam=0x7a2a1e,gil=0xc08a3a,fas=0x5a2a1c,cal=0xa8785a,sti=0x9a6a30,pel=0xb07a56,cin=0xd0a040,K=1.28,occhi=Color(2.2,1.0,.25)},
 uriano={cam=0xc9b894,gil=0xa8946a,fas=0x6a2f26,cal=0x5f6a5c,sti=0x4a5248,pel=0x7f958c,cin=0x8a7a44,K=.98,occhi=Color(.5,1.8,1.5)},
 stele={cam=0xcfc6aa,gil=0xcfc6aa,fas=0xb8ae92,cal=0xbdb397,sti=0xa89e84,pel=0xcfc6aa,cin=0xb8ae92,K=1.16,pietra=1,occhi=Color(1.7,.8,.3)},
 prelato={cam=0xbfb48e,gil=0x6a2a4a,fas=0xb89a44,cal=0x4a2438,sti=0x2a2024,pel=0x8fa094,cin=0xb89a44,K=1.1,gonf=1.4,occhi=Color(.6,1.9,1.2)},
 tauro={cam=0x6a5a48,gil=0x7a5c2c,fas=0xb08a3a,cal=0x4a3a34,sti=0x2f2826,pel=0x5a4a42,cin=0xb08a3a,K=1.42,occhi=Color(.5,2.0,1.7)},
 nunzia={cam=0xe8dcc8,gil=0x3f5a7a,fas=0xe0603a,cal=0x5a4a5a,sti=0x3a2a24,pel=0xd6a482,cin=0xe8dcc8,K=.9,donna=1},
 pescecane={cam=0x5f7684,gil=0x5f7684,fas=0xc8ccc4,cal=0x4a5f6c,sti=0x3c4e5a,pel=0x5f7684,cin=0x4a5f6c,K=1.34,pancia=1,occhi=Color(1.9,1.5,.5)},
 rosetta={cam=0xe8dcc8,gil=0x8a3a4a,fas=0x5aa6d8,cal=0x6a4a5a,sti=0x3a2a24,pel=0xd6a88a,cin=0xe8dcc8,K=.9,donna=1},
 fiordaliso={cam=0xe8e0d0,gil=0x5aa6d8,fas=0x8a6a3a,cal=0x6a5a48,sti=0x3a2a20,pel=0xd6a88a,cin=0xe8e0d0,K=.9},
 baborca={cam=0x5a6a62,gil=0x5a6a62,fas=0x3f5650,cal=0x4a5a54,sti=0x24302c,pel=0xa9b098,cin=0xa9b098,K=1.08,gonf=1.3,donna=1},baborcat={cam=0x5a6a62,gil=0x5a6a62,fas=0x3f5650,cal=0x4a5a54,sti=0x24302c,pel=0xa9b098,cin=0xa9b098,K=1.08,gonf=1.3,donna=1},
 eremita={cam=0xb8ac92,gil=0xa89c82,fas=0x6a5a44,cal=0x9a8e74,sti=0x4a3c2e,pel=0xb98a68,cin=0xb98a68,K=.92},
 carceriere={cam=0x4a4038,gil=0x3a2c22,fas=0x2a2420,cal=0x3a342e,sti=0x1c1612,pel=0xa88468,cin=0x2a2018,K=1.3,pancia=1,occhi=Color(2.0,.9,.2)},
 dragut={cam=0xe8dcc0,gil=0x1f4a44,fas=0xc9942e,cal=0x7a1f1c,sti=0x9a5a2a,pel=0x9a6a48,cin=0xc9942e,K=1.06,gonf=1.3,occhi=Color(2.0,1.2,.3)},
 rotari={cam=0xc8bda6,gil=0xb4a98f,fas=0x8c8068,cal=0xa89c82,sti=0x8c8068,pel=0xcabfa8,cin=0x9a8e74,K=1.2,pietra=1,occhi=Color(.5,1.5,2.0)},
 orco={cam=0x8a6a48,gil=0x5a4430,fas=0x3a2a1e,cal=0x4a3826,sti=0x9a7a58,pel=0x9a7a58,cin=0x9a7a58,K=1.32,pancia=1,occhi=Color(2.2,1.3,.3)},
 serpe={cam=0x3f5a4a,gil=0x4a6a54,fas=0xc9b06a,cal=0x2f463a,sti=0x2f463a,pel=0x5a7a5e,cin=0x4a6a54,K=1.0,magro=1,occhi=Color(2.4,1.7,.3)},
 almissa={cam=0xe4dcc8,gil=0xd8cfb8,fas=0x5a1c18,cal=0x3a3a44,sti=0x241c18,pel=0xb0a890,cin=0x5a4030,K=1.04,occhi=Color(1.8,.35,.2)},
 cavalletta={cam=0xc9bb8a,gil=0x8a8a44,fas=0x6a4a2c,cal=0x6a5a34,sti=0x5a4a2a,pel=0x9aa052,cin=0x8a8a44,K=.94,magro=1,occhi=Color(1.0,.28,.08)},
 locusta={cam=0x7f8f3a,gil=0x9aa648,fas=0xd0a840,cal=0x5f6d2e,sti=0x4a5626,pel=0xa8b456,cin=0xd0a840,K=1.06,magro=1,occhi=Color(1.3,.36,.08)},
 masnadiero={cam=0x5a5a48,gil=0x2f3f30,fas=0x7a2a1e,cal=0x4a3e30,sti=0x1f1814,pel=0xa87c5c,cin=0x2f3f30,K=1.02,gonf=1.15,occhi=Color(1.8,1.1,.35)},
 carbonaio={cam=0x2e2826,gil=0x1f1b1b,fas=0x5a3a22,cal=0x2a2422,sti=0x161212,pel=0x3a302c,cin=0x2a2220,K=1.3,pancia=1,occhi=Color(3.2,1.1,.25)},
 doppio={cam=0xe6dfd0,gil=0x30201f,fas=0x9c1f1a,cal=0x2a2631,sti=0x19120f,pel=0xb27a58,cin=0x5a3a22,gonf=1.22,occhi=Color(1.8,2.0,2.6)},
 calcante={cam=0xd6cdb8,gil=0xc4b99f,fas=0x5a2f5e,cal=0xa89c84,sti=0x6a5640,pel=0xa88a72,cin=0xc99a45,K=1.08,magro=1,gonf=1.3,occhi=Color(1.4,.8,2.4)},
 carmela={cam=0xd8c3a0,gil=0x7a4a3a,fas=0xe4d8bc,cal=0x4a3a44,sti=0x241a18,pel=0xc89a7a,cin=0xc89a7a,K=.92,donna=1},
 nicola={cam=0xd9cfb8,gil=0x4a5648,fas=0x5a4030,cal=0x4a4238,sti=0x241c16,pel=0xb98864,cin=0xb98864,K=1.0},
 piccolo={cam=0xe4dcc4,gil=0xe4dcc4,fas=0x4a6a7a,cal=0x4a5a6a,sti=0x7a5638,pel=0xd2a07c,cin=0xe4dcc4,K=1.12,bimbo=1},
 converso={cam=0x5d4b39,gil=0x5d4b39,fas=0xcdb98c,cal=0x4d3e30,sti=0x3a2c20,pel=0xb98864,cin=0xb98864,K=.97},
 nunziata={cam=0xe4dccb,gil=0x3a2a24,fas=0xa3221c,cal=0x4a3a2c,sti=0x1f1814,pel=0xb8845e,cin=0xb8845e,K=.92,donna=1,gonf=1.15},
 cataldo={cam=0xe2d8c0,gil=0x8a8272,fas=0x6a4a34,cal=0x5a5248,sti=0x3a2e26,pel=0xb88a66,cin=0xb88a66,K=.98},
 esattore={cam=0xd8cdb4,gil=0x2a2a34,fas=0x6a2430,cal=0x24242c,sti=0x17161a,pel=0xd8b898,cin=0x8a7a44,K=.94},
 pastore={cam=0xd8ccb0,gil=0x5a4a38,fas=0x7a5a34,cal=0x4a4034,sti=0x2f241c,pel=0xb08460,cin=0xb08460,K=1.0},
 custode={cam=0x4a4650,gil=0x3c3842,fas=0x8a2f22,cal=0x322e38,sti=0x1c181e,pel=0xc09a7c,cin=0xc09a7c,K=.98},
 biancal={cam=0xc4d4e6,gil=0xa8bcd6,fas=0xd9c88a,cal=0x9fb4d0,sti=0xb8c8de,pel=0xdde6f0,cin=0xd9c88a,K=.86,donna=1,occhi=Color(.8,1.4,2.0)},
 rocco={cam=0xf0ebe0,gil=0x4a3a35,fas=0xc4281e,cal=0x3a2e2c,sti=0x1c1412,pel=0xb98260,cin=0xb98260,gonf=1.2},
 campanaro={cam=0x7a6a50,gil=0x4a3f33,fas=0x3a4a5a,cal=0x3f362d,sti=0x241c16,pel=0xc08d6a,cin=0xc08d6a,K=1.05,pancia=1},
 donato={cam=0xe4dccb,gil=0x3d4a5c,fas=0x2f5f8f,cal=0x3d4a5c,sti=0x2a211c,pel=0xa8704e,cin=0xa8704e,K=1.06,gonf=1.1}}
static var cambi:={} # colori scritti nei pezzi, scambiati per la variante che si sta facendo
static func C(h:int)->Color: return Geo.col(cambi.get(h,h))
# "specie@zona": la stessa gente, vestita e armata come il posto (varianti in gioco.json)
static func base(tipo:String)->Dictionary:
	if not "@" in tipo: return B[tipo]
	var d:Dictionary=B[tipo.get_slice("@",0)].duplicate(); var q:Dictionary=Terreno.gioco().varianti[tipo].col
	for k in q: d[k]=Color(q[k][0],q[k][1],q[k][2]) if k=="occhi" else int(q[k])
	return d
var g:Geo; var sk:Skeleton3D; var t:String; var K:=1.0; var c:={}; var H:Dictionary; var irr:=0.0
static var fatti:={}; static var lame:={}
static func fai(s:Skeleton3D,tipo:String)->Dictionary:
	if not fatti.has(tipo):
		if "@" in tipo: var q:Dictionary=Terreno.gioco().varianti[tipo].cambi; for k in q: cambi[k.hex_to_int()]=q[k].hex_to_int()
		fatti[tipo]=Corpo.new(s,tipo).crea(); cambi={}
	var d:Dictionary=base(tipo); var mat:=ShaderMaterial.new(); mat.shader=load("res://shader/personaggio.gdshader"); mat.set_shader_parameter("pietra",1.0 if d.has("pietra") else 0.0); mat.set_shader_parameter("occhi",d.get("occhi",Color(1,1,1))); mat.set_shader_parameter("pelle",Color.hex((int(d.pel)<<8)|255))
	var mi:=MeshInstance3D.new(); mi.name="Corpo"; mi.mesh=fatti[tipo]; mi.material_override=mat; s.add_child(mi); mi.skin=s.create_skin_from_rest_transforms(); mi.skeleton=NodePath("..")
	return {mesh=mi,mat=mat}
var vt:=""; var D0:Dictionary; var S_ # corpo di base, e per il brigante la partita: aspetto e vesti
func _init(s:Skeleton3D,tipo:String,S=null):
	sk=s; t=tipo.get_slice("@",0); vt=tipo; S_=S if S else Salva.nuova() if tipo=="brigante" else null; D0=base_brigante(S_) if S_ else base(tipo); var d:Dictionary=D0; g=Geo.new(true,hash(t)); g.fine=true; g.varia=.07 if d.has("pietra") else .045; K=d.get("K",1.0); irr=.03 if d.has("pietra") else 0.0
	for k in ["cam","gil","fas","cal","sti","pel","cin"]: c[k]=C(d[k])
	H=w({Head=1})
func w(d:Dictionary)->Dictionary:
	var o:={}
	for k in d: o[sk.find_bone(k)]=float(d[k])
	return o
func Y(y,rx,rz,z,k,d)->Array: return [Vector3(0,y,z),Vector3(0,0,rz*K),Vector3(rx*K,0,0),k,w(d)]
func T(x,y,z,rx=0.0,ry=0.0,rz=0.0)->Transform3D: return Transform3D(Basis.from_euler(Vector3(rx,ry,rz)),Vector3(x,y,z))
func R(p:Vector3,rx,rz,k,p2=null)->Array: return [p,Vector3(0,0,rz),Vector3(rx,0,0),k,H if p2==null else p2] # anello orizzontale
func toro(tr:Transform3D,ra:float,r:float,n:int,k:Color,p:Dictionary,arco:=TAU):
	var L:=[]
	for i in n+1: var a:=arco*i/n; var d:=tr.basis*Vector3(cos(a),sin(a),0); L.append([tr*Vector3(cos(a)*ra,sin(a)*ra,0),d*r,tr.basis.z*r,k,p])
	g.tubo(L,5,arco<TAU,arco<TAU)
func asta(a:Vector3,b:Vector3,r:float,k:Color,p:Dictionary,r2:=-1.0,n:=5):
	var d:=(b-a).normalized(); var u:=d.cross(Vector3.UP if absf(d.y)<.9 else Vector3.RIGHT).normalized(); var v:=d.cross(u); if r2<0: r2=r
	g.tubo([[a,u*r,v*r,k,p],[b,u*r2,v*r2,k,p]],n)
# veste attorno alle gambe, dall'altezza y0 a y1; segue cosce e polpacci
func gonna(k:Color,k2:Color,y0:float,y1:float,r0:Vector2,r1:Vector2,o:={}):
	var n:int=int(o.get("n",16)*1.5/2)*2; var f:int=o.get("f",7); var pg:float=maxf(o.get("pieghe",.0),.028); var ap:=int(ceil(n/16.0)); var spacco:bool=o.get("spacco",false); var P:=[]; var z0:float=o.get("z",-.025)
	for j in f+1:
		var u:=float(j)/f; var e:=pow(u,o.get("curva",1.0)); var q:=[]
		for i in n: var a:=TAU*(i+.5)/n; var pp:=1+pg*u*(1 if i%2 else -1); q.append(Vector3(sin(a)*lerpf(r0.x,r1.x,e)*K*pp,lerpf(y0,y1,u)+(o.get("frangia",0.0)*(i%2) if j==f else 0.0),z0+cos(a)*lerpf(r0.y,r1.y,e)*K*pp))
		P.append(q)
	var ww:=func(p:Vector3):
		var l:=smoothstep(-.1,.1,p.x); var th:=clampf((y0-p.y)/.34,0,.78); var ca:=smoothstep(.6,.2,p.y)*.75
		return w({pelvis=1-th,thigh_l=th*(1-ca)*l+.001,thigh_r=th*(1-ca)*(1-l)+.001,calf_l=th*ca*l+.001,calf_r=th*ca*(1-l)+.001})
	for j in f:
		for i in n:
			if spacco and (i<ap or i>=n-ap) and j>0: continue
			var e:=(i+1)%n; var a=P[j][i]; var b=P[j][e]; var d=P[j+1][i]; var h=P[j+1][e]; var kk:Color=k2 if j>=f-1 else k
			if o.has("righe") and j%2: kk=o.righe
			for z in [[a,b,d],[b,h,d]]:
				var W:=[ww.call(z[0]),ww.call(z[1]),ww.call(z[2])]; g.tri(z[0],z[2],z[1],kk,[W[0],W[2],W[1]]); g.tri(z[0],z[1],z[2],kk.darkened(.35),W)
func capelli(k:Color,fine:float,largo:=.085,fr:=true):
	g.tubo([R(Vector3(0,1.66,-.028),.084,.082,k),R(Vector3(0,1.74,-.016),.087,.1,k),R(Vector3(0,1.8,-.014),.07,.088,k),R(Vector3(0,1.832,-.016),.03,.04,k)],10)
	if fine<1.6:
		var L:=[]; var y:=1.72; var n:=7
		for i in n: var u:=i/(n-1.0); var yy:=lerpf(y,fine,u); var s:=smoothstep(1.62,1.45,yy); L.append(R(Vector3(sin(u*5)*.01,yy,-.045-.075*s-.02*u),largo*(1+.5*sin(u*PI)*.6)*(1-.55*pow(u,3)),.05*(1-.5*u),k,w({Head=1-s+.001,spine_03=s*(1-smoothstep(1.3,1.0,yy))+.001,spine_01=smoothstep(1.3,1.0,yy)+.001})))
		g.tubo(L,8,true,true,.06)
	if fr:
		for s in [-1,1]: g.tubo([R(Vector3(s*.03,1.8,.075),.034,.02,k),R(Vector3(s*.074,1.72,.066),.02,.026,k),R(Vector3(s*.082,1.6,.045),.014,.02,k),R(Vector3(s*.08,1.5,.045),.005,.008,k)],5)
func crea()->ArrayMesh:
	corpo()
	if not t in ["elefante","stele","tauro","pescecane","serpe","cavalletta","locusta","folletto","scalzo","scazzamurill","piccolo"]: sartoria()
	if has_method("v_"+t): call("v_"+t)
	if "@" in vt: segno(Terreno.gioco().varianti[vt].segno)
	return g.mesh()
func corpo():
	var d:Dictionary=D0; var donna:=d.has("donna"); var pan:=d.has("pancia"); var mag:=d.has("magro"); var st:=d.has("pietra"); var vi:=.8 if donna else .86 if mag else 1.0; var pz:=.035 if pan else 0.0; var se:=.022 if donna else 0.0
	g.tubo([Y(.83,.15,.115,-.02,c.cal,{pelvis=1}),Y(.93,.17+(.012 if donna else 0.0),.125,-.03,c.cal,{pelvis=1}),Y(1.0,.158*lerpf(1,vi,.5),.122+pz*.6,-.025+pz*.5,c.fas,{pelvis=.75,spine_01=.25}),
		Y(1.075,.152*vi,.118*vi+pz,-.015+pz*.8,c.fas,{pelvis=.25,spine_01=.75}),Y(1.1,.15*vi,.115*vi+pz,-.012+pz*.8,c.gil,{spine_01=1}),Y(1.18,.162*vi,.12*vi+pz,-.01+pz*.8,c.gil,{spine_01=.4,spine_02=.6}),
		Y(1.29,.19*lerpf(1,vi,.55),.132+pz*.4+se,-.012+se,c.gil,{spine_02=.5,spine_03=.5}),Y(1.39,.2*lerpf(1,vi,.45),.13,-.025,c.gil,{spine_03=1}),Y(1.46,.165*lerpf(1,vi,.4),.11,-.04,c.cam,{spine_03=1}),
		Y(1.505,.08,.075,-.025,c.pel,{spine_03=.6,neck_01=.4})],12,true,true,irr)
	var kn:=.84 if donna else 1.0
	g.tubo([Y(1.48,.062*kn,.065*kn,-.02,c.pel,{spine_03=.3,neck_01=.7}),Y(1.55,.054*kn,.06*kn,-.005,c.pel,{neck_01=1}),Y(1.6,.055*kn,.062*kn,.005,c.pel,{neck_01=.3,Head=.7})],8)
	if not t in ["elefante","decollato","serpe","cavalletta","locusta","pescecane","stele","tauro"]: testa(1.1 if st and not donna else .95 if donna else 1.0,d)
	for s in [-1,1]: arto(s,d)
	if not d.has("bimbo"): giunture(d)
# snodi di legno a gomiti, polsi e ginocchia, come in un presepe. Perni d'ottone e mascella mobile solo a pupi e fantocci
func giunture(d:Dictionary):
	var Ka:=K*(.86 if d.has("donna") else .84 if d.has("magro") else lerpf(1,.86,clampf((K-1.2)*3,0,1))); var Kg:=K*(.88 if d.has("magro") or d.has("donna") else 1.0); var go:float=d.get("gonf",1.0); var le:Color=(c.pel as Color).darkened(.12); var gh:=C(0xb08a48)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; var br:=w({("upperarm_"+L):.5,("lowerarm_"+L):.5}); var gi:=w({("thigh_"+L):.5,("calf_"+L):.5}); var po:=w({("hand_"+L):.5,("lowerarm_"+L):.5})
		g.sasso(T(s*.47,1.44,-.07).scaled_local(Vector3(.062,.066,.066)*Ka*go),le,1,0,0,br); g.sasso(T(s*.728,1.44,-.07).scaled_local(Vector3.ONE*.037*Ka),le,1,0,0,po); g.sasso(T(s*.09,.475,.004).scaled_local(Vector3(.07,.068,.076)*Kg),le,1,0,0,gi)
		if not t in ["paladino","fantoccio"]: continue
		g.tubo([[Vector3(s*.47,1.44,-.07-.075*Ka*go),Vector3(.016,0,0),Vector3(0,.016,0),gh,br],[Vector3(s*.47,1.44,-.07+.075*Ka*go),Vector3(.016,0,0),Vector3(0,.016,0),gh,br]],6); g.tubo([[Vector3(s*.09-.08*Kg,.475,.004),Vector3(0,.017,0),Vector3(0,0,.017),gh,gi],[Vector3(s*.09+.08*Kg,.475,.004),Vector3(0,.017,0),Vector3(0,0,.017),gh,gi]],6)
		g.scatola(T(s*.026,1.598,.088,-.1),Vector3(.0045,.052,.03),(c.pel as Color).darkened(.75),H)
func testa(kt:float,d:Dictionary):
	var ch:=.82 if d.has("donna") else 1.0; var h:=func(y,rx,rz,z): return R(Vector3(0,y,z),rx*kt,rz*kt,c.pel)
	g.tubo([h.call(1.565,.036*ch,.042*ch,.05),h.call(1.59,.058*ch,.07*lerpf(1,ch,.4),.035),h.call(1.635,.07*lerpf(1,ch,.4),.09,.022),h.call(1.69,.077,.098,.012),h.call(1.745,.076,.097,.004),h.call(1.79,.06,.08,-.004),h.call(1.815,.03,.04,-.008)],10,true,true,irr*.5)
	var acc:=d.has("occhi"); var bi:=d.has("bimbo"); var pe:Color=c.pel; var om:=pe.darkened(.22); var lu:=pe.lightened(.07)
	var pz:=func(x,y,z,sx,sy,sz,k,r=0.0,n=1): g.sasso(T(x,y,z,0,0,r).scaled_local(Vector3(sx,sy,sz)),k,n,0,0,H)
	if bi: pz.call(0,1.662,.112,.015,.015,.015,pe,0,0)
	else: # naso: radice, dorso, punta e narici; arcate, zigomi, mento
		g.tubo([[Vector3(0,1.706,.098),Vector3(.0085,0,0),Vector3(0,.004,.01),pe,H],[Vector3(0,1.683,.111),Vector3(.0095,0,0),Vector3(0,.005,.012),pe,H],[Vector3(0,1.66,.123),Vector3(.0125*ch,0,0),Vector3(0,.008,.012),lu,H],[Vector3(0,1.65,.116),Vector3(.011*ch,0,0),Vector3(0,.007,.009),om,H]],7)
		for s in [-1,1]: pz.call(s*.011*ch,1.653,.113,.0065,.006,.008,pe); g.scatola(T(s*.034,1.711,.0965,-.25,s*.32,-s*(.08 if ch<1 else .16)),Vector3(.046,.009 if ch<1 else .0125,.02),pe.darkened(.35) if acc else C(0x1d1210),H,.7); pz.call(s*.05*lerpf(1,ch,.4),1.665,.072,.017,.012,.019,lu)
		pz.call(0,1.585,.094*lerpf(1,ch,.25),.02*ch,.014,.014,pe)
	var la:=pe.lerp(C(0x7a2a20),.55 if ch<1 else .28) # labbra
	g.scatola(T(0,1.6265,.1035,-.35),Vector3(.036,.0075,.013),la.darkened(.12),H,.55); g.scatola(T(0,1.6185,.103,.35),Vector3(.03,.0085,.013),la,H,.8); g.scatola(T(0,1.6225,.1075),Vector3(.036,.0022,.006),pe.darkened(.7),H)
	for s in [-1,1]:
		if bi: g.scatola(T(s*.034,1.69,.094),Vector3(.036,.034,.02),C(0xf0e8dc),H); g.scatola(T(s*.033,1.688,.097),Vector3(.022,.028,.02),C(0x140d0c),H)
		else:
			pz.call(s*.033,1.69,.0935,.0185,.0115,.0125,om) # l'orbita
			if not acc: pz.call(s*.033,1.69,.0965,.0145,.0085,.0125,C(0xe6ddd0)); pz.call(s*.0325,1.69,.1045,.0062,.0066,.006,C(0x4a3020)); pz.call(s*.0325,1.69,.1085,.003,.0032,.003,C(0x0c0808),0,0)
			else: pz.call(s*.033,1.69,.0985,.0135,.0075,.0115,Color(0,0,0,0))
			g.scatola(T(s*.033,1.6985,.1025,.35,s*.2,-s*.1),Vector3(.032,.0055,.017),pe,H,.8); g.scatola(T(s*.033,1.6815,.1005,-.3,s*.2),Vector3(.027,.0035,.014),pe,H,.8) # palpebre
		# orecchie: padiglione e lobo
		toro(T(s*.081*kt,1.685,-.002,0,s*1.25,0),.0165,.0048,8,pe,H); pz.call(s*.079*kt,1.683,-.002,.005,.014,.011,om); pz.call(s*.08*kt,1.664,.003,.005,.007,.006,pe)
# quello che fa una veste cucita: colletto, orli, bottoni, cintura con la fibbia, polsini, suole
func sartoria():
	var d:=D0; var donna:=d.has("donna"); var st:=d.has("pietra"); var pan:=d.has("pancia"); var vi:=.8 if donna else .86 if d.has("magro") else 1.0; var pz:=.035 if pan else 0.0; var cu:Color=(C(0x3a2415) if not st else (c.fas as Color).darkened(.2)); var ot:=C(0xb08a48) if not st else (c.fas as Color).lightened(.15)
	# colletto rialzato e orlo del panciotto
	g.tubo([Y(1.468,.1,.09,-.03,c.cam,{spine_03=.8,neck_01=.2}),Y(1.5,.079,.08,-.02,(c.cam as Color).lightened(.05),{spine_03=.5,neck_01=.5}),Y(1.522,.076,.079,-.014,(c.cam as Color).darkened(.1),{spine_03=.35,neck_01=.65})],12,false,false)
	for q in [[1.005,.163*lerpf(1,vi,.5),.127+pz*.6,-.025+pz*.5,{pelvis=.7,spine_01=.3}],[1.088,.156*vi,.122*vi+pz,-.013+pz*.8,{pelvis=.1,spine_01=.9}]]: g.tubo([Y(q[0]-.009,q[1],q[2],q[3],(c.fas as Color).darkened(.28),q[4]),Y(q[0]+.009,q[1],q[2],q[3],(c.fas as Color).darkened(.28),q[4])],14)
	if not donna: # cinghia e fibbia
		var y:=1.045; var rz:=(.122+pz*.7)*K; var z0:=-.02+pz*.65; g.tubo([Y(y-.018,.16*lerpf(1,vi,.7),.123+pz*.75,z0,cu,{pelvis=.45,spine_01=.55}),Y(y+.018,.16*lerpf(1,vi,.7),.123+pz*.75,z0,cu,{pelvis=.45,spine_01=.55})],14)
		var p:=w({pelvis=.45,spine_01=.55}); for q in [[0,.024,.056,.008],[0,-.024,.056,.008],[-.028,0,.008,.05],[.028,0,.008,.05],[.004,0,.036,.006]]: g.scatola(T(q[0],y+q[1],z0+rz+.012),Vector3(q[2],q[3],.012),ot,p)
	# abbottonatura
	for i in 0 if donna else 5:
		var u:=i/4.0; var y:=lerpf(1.13,1.4,u); var zf:=lerpf(-.01+pz*.8+(.118*vi+pz)*K,-.02+(.131+pz*.2+(.022 if donna and u>.4 and u<.9 else 0.0))*K,smoothstep(0,.6,u))+(.008 if u<.9 else -.004); var p:=w({spine_01=1-u+.001,spine_03=u+.001})
		g.sasso(T(.012*K,y,zf).scaled_local(Vector3(.0085,.0085,.005)),ot,1,0,0,p); if i<4: g.scatola(T(-.004,y+.034,zf-.001),Vector3(.005,.062,.007),(c.gil as Color).darkened(.38),p)
	var Ka:=K*(.86 if donna else .84 if d.has("magro") else lerpf(1,.86,clampf((K-1.2)*3,0,1))); var Kg:=K*(.88 if d.has("magro") or donna else 1.0); var go:float=d.get("gonf",1.0)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; var an:=func(x,r,k,q,l=.007): return [[Vector3(s*(x-l),1.44,-.07),Vector3(0,r*Ka,0),Vector3(0,0,r*Ka)*s,k,w(q)],[Vector3(s*(x+l),1.44,-.07),Vector3(0,r*Ka,0),Vector3(0,0,r*Ka)*s,k,w(q)]]
		if not (donna and t in ["leucasia","sirena","cristalda"]):
			g.tubo(an.call(.212,.081*go,(c.cam as Color).darkened(.24),{("upperarm_"+L):1.0}),10); g.tubo(an.call(.628,.047*go,(c.cam as Color).darkened(.2),{("lowerarm_"+L):1.0},.012),10); g.tubo(an.call(.705,.0395,(c.cin as Color).darkened(.25),{("lowerarm_"+L):1.0}),10)
			for i in 3: g.tubo(an.call(.4+i*.022,(.06+.003*(i%2))*go,(c.cam as Color).darkened(.07),{("upperarm_"+L):.8,("lowerarm_"+L):.2},.006),10) # le grinze al gomito
		if t in ["sirena","berta"]: continue
		var so:=(c.sti as Color).darkened(.45); var fo:=w({("foot_"+L):1}); var ba:=w({("foot_"+L):.4,("ball_"+L):.6}) # suola, tacco, cinturino
		g.scatola(T(s*.092,.008,-.075),Vector3(.076,.03,.07),so,fo); g.tubo([[Vector3(s*.092,.007,-.04),Vector3(.04,0,0),Vector3(0,.009,0),so,fo],[Vector3(s*.092,.007,.08),Vector3(.053,0,0),Vector3(0,.009,0),so,ba],[Vector3(s*.092,.007,.17),Vector3(.044,0,0),Vector3(0,.009,0),so,w({("ball_"+L):1})],[Vector3(s*.092,.009,.205),Vector3(.022,0,0),Vector3(0,.008,0),so,w({("ball_"+L):1})]],8)
		g.tubo([[Vector3(s*.09,.108,-.034),Vector3(0,0,.057*Kg),Vector3(.049*Kg,0,0),cu,fo],[Vector3(s*.09,.126,-.035),Vector3(0,0,.057*Kg),Vector3(.049*Kg,0,0),cu,fo]],10); g.scatola(T(s*(.09+.05*Kg),.117,-.02),Vector3(.008,.024,.02),ot,fo)
func arto(s:int,d:Dictionary):
	var L:="l" if s>0 else "r"; var gonf:float=d.get("gonf",1.0); var Ka:=K*(.86 if d.has("donna") else .84 if d.has("magro") else lerpf(1,.86,clampf((K-1.2)*3,0,1)))
	var A:=func(x,r1,r2,k,q,z=-.07,y=1.44):
		var e:={}
		for b in q: e[b if b in ["spine_03"] else b+"_"+L]=q[b]
		return [Vector3(s*x,y,z),Vector3(0,r1*Ka,0),Vector3(0,0,r2*Ka)*s,k,w(e)]
	var nude:=d.has("donna") and t in ["leucasia","sirena","cristalda"]; var ma:Color=c.pel if nude else c.cam
	g.tubo([A.call(.1,.085,.085,ma,{clavicle=.5,spine_03=.5},-.05,1.425),A.call(.17,.082,.085,ma,{clavicle=.55,upperarm=.45},-.066,1.44),A.call(.225,.075*gonf,.075*gonf,ma,{upperarm=1}),
		A.call(.32,.066*gonf,.066*gonf,ma,{upperarm=1}),A.call(.42,.056*gonf,.056*gonf,ma,{upperarm=.85,lowerarm=.15}),A.call(.47,.054*gonf,.055*gonf,ma,{upperarm=.5,lowerarm=.5}),
		A.call(.52,.056*gonf,.056*gonf,ma,{upperarm=.12,lowerarm=.88}),A.call(.6,.05*gonf*gonf,.05*gonf*gonf,ma,{lowerarm=1}),A.call(.645,.04,.04,c.cin,{lowerarm=1}),A.call(.7,.036,.036,c.cin,{lowerarm=1}),A.call(.725,.03,.029,c.pel,{lowerarm=.6,hand=.4})],8,true,true,irr)
	g.tubo([A.call(.715,.022,.028,c.pel,{lowerarm=.4,hand=.6}),A.call(.76,.02,.043,c.pel,{hand=1}),A.call(.81,.018,.046,c.pel,{hand=1}),A.call(.85,.013,.04,c.pel,{hand=1})],6)
	for f in ["index","middle","ring","pinky","thumb"]:
		var Q:=[]; if sk.find_bone("%s_01_%s"%[f,L])<0: continue
		for j in 3:
			var b:=sk.find_bone("%s_0%d_%s"%[f,j+1,L]); var p:=sk.get_bone_global_rest(b).origin; var dir:=sk.get_bone_global_rest(b).basis.y.normalized(); var u:=dir.cross(Vector3.UP).normalized(); var r:=(.0115-.0012*j)*(1.35 if d.has("pietra") else .95 if d.has("donna") else 1.12)
			Q.append([p,u.cross(dir)*r,u*r,c.pel,{b:1.0} if j==0 else {b:.5,sk.find_bone("%s_0%d_%s"%[f,j,L]):.5}])
			if j==2: Q.append([p+dir*.026,u.cross(dir)*r*.7,u*r*.7,c.pel,{b:1.0}])
		g.tubo(Q,5)
	var Kg:=K*(.88 if d.has("magro") or d.has("donna") else 1.0)
	var G:=func(y,r1,r2,k,q,z=0.0,x=.09):
		var e:={}
		for b in q: e[b if b=="pelvis" else b+"_"+L]=q[b]
		return [Vector3(s*x,y,z),Vector3(0,0,r2*Kg),Vector3(r1*Kg,0,0),k,w(e)]
	var stiv:bool=not t in ["contadino","pescatore","galeotto","tarantata","cristalda","schermidore"]; var po:Color=C(0xb3261e) if t in ["folletto","scalzo","scazzamurill"] else c.sti if stiv else c.pel if t!="schermidore" else c.cal
	g.tubo([G.call(.06,.043,.055,c.sti,{foot=1},-.03),G.call(.12,.044,.052,c.sti,{foot=.5,calf=.5},-.036),G.call(.2,.05,.056,po,{calf=1},-.034),G.call(.33,.062,.068,po,{calf=1},-.028),G.call(.43,.066,.07,po if stiv else c.cal,{calf=1},-.01),
		G.call(.445,.074 if stiv else .068,.078 if stiv else .072,po if stiv else c.cal,{calf=.9,thigh=.1},-.006),G.call(.47,.06,.066,c.cal,{calf=.75,thigh=.25}),G.call(.53,.064,.07,c.cal,{calf=.5,thigh=.5}),G.call(.59,.068,.075,c.cal,{calf=.15,thigh=.85}),
		G.call(.72,.081,.09,c.cal,{thigh=1}),G.call(.85,.092,.1,c.cal,{thigh=.9,pelvis=.1},-.01),G.call(.95,.09,.098,c.cal,{thigh=.35,pelvis=.65},-.02,.08)],8,true,true,irr)
	var F:=func(z,rx,h2,q): return [Vector3(s*.092,h2*.5,z),Vector3(rx,0,0),Vector3(0,h2*.5,0),c.sti,w(q)]
	g.tubo([F.call(-.1,.034,.075,{("foot_"+L):1}),F.call(-.05,.042,.1,{("foot_"+L):1}),F.call(.03,.045,.1,{("foot_"+L):1}),F.call(.1,.05,.068,{("foot_"+L):.5,("ball_"+L):.5}),F.call(.17,.042,.05,{("ball_"+L):1}),F.call(.2,.022,.034,{("ball_"+L):1})],8,true,true,0,.35)
# ---- vesti e segni ----
func fascia_testa(k:Color): g.tubo([R(Vector3(0,1.735,-.004),.09,.111,k),R(Vector3(0,1.765,-.006),.088,.109,k)],10); g.tubo([R(Vector3(.05,1.75,-.1),.02,.012,k),R(Vector3(.06,1.6,-.135),.022,.008,k,w({Head=.6,spine_03=.4})),R(Vector3(.065,1.48,-.14),.012,.005,k,w({spine_03=1}))],4)
func bretelle(k:Color):
	for s in [-1,1]:
		for i in 6: var u:=i/5.0; g.scatola(T(s*lerpf(.115,.085,u)*K,lerpf(1.44,1.1,u),(.082+.034*sin(minf(u*1.7,1)*PI*.5))*K,-.25*(1-u)),Vector3(.035,.09,.016),k,w({spine_03=1-u,spine_01=u+.001}))
func alghe(n:int,k:=0x5f7a5c):
	for i in n: var a:=g.rng.randf()*TAU; var y:=g.rng.randf_range(1.0,1.47); var x:=sin(a)*.17*K; var z:=cos(a)*.12*K-.02; var p:=w({("spine_03" if y>1.25 else "spine_01"):1}); g.tubo([[Vector3(x,y,z),Vector3(.014,0,0),Vector3(0,0,.014),C(k),p],[Vector3(x*1.12,y-.12,z*1.14),Vector3(.018,0,0),Vector3(0,0,.007),C(k).darkened(.2),p],[Vector3(x*1.1,y-g.rng.randf_range(.18,.3),z*1.1),Vector3(.004,0,0),Vector3(0,0,.004),C(k),p]].map(func(q): return [q[0],q[2],q[1],q[3],q[4]]),4)
func rete(n:int,k:=0x4d5a5c,y1:=1.02):
	for e in [-1,1]:
		for i in n:
			var a0:=TAU*i/n; var Q:=[]
			for j in 6: var u:=j/5.0; var a:float=a0+e*u*1.25; var rx:float=lerpf(.196,.18,u)+.026*sin(u*PI); var rz:float=.142+.016*sin(u*PI); Q.append([Vector3(sin(a)*rx*K,lerpf(1.43,y1,u),cos(a)*rz*K-.02),Vector3(0,.0075,0),Vector3(cos(a),0,-sin(a))*.0075,C(k),w({spine_03=1-u,spine_01=u+.001})])
			g.tubo(Q,4)
# ---- il brigante: ogni pezzo si cambia ----
const PELLI=[0xe0b896,0xc99474,0xb27a58,0x8f5c40,0x6a4230]
const CHIOME=[0x171216,0x3a2418,0x6e4424,0xa8763c,0x8a2f1c,0xb8b2a8]
const TINTE=[0xa3221c,0x24506e,0x3f5a34,0xb8822e,0x5a2f5e,0x2a262c]
const TAGLI=["Corti","Lunghi","Raccolti","Rasati"]; const BARBE=["Senza","Corta","Baffi","Lunga"]
static func chiave(S)->String: return JSON.stringify([S.asp,S.eq.testa,S.eq.busto,S.eq.manto,Robe.addosso(S).has("stella"),S.npc.get("coda",0),Robe.bevuta])
static func base_brigante(S)->Dictionary:
	var d:Dictionary=B.brigante.duplicate(); d.pel=PELLI[S.asp.pelle]; d.fas=TINTE[S.asp.tinta]
	if S.asp.corpo==1: d.donna=1; d.K=.94; d.gonf=1.12
	d.merge({saio={cam=0x5d4b39,gil=0x5d4b39,fas=0xcdb98c,cal=0x4d3e30,sti=0x3a2c20,cin=0x5d4b39,gonf=1.35},corazza={cam=0x7a3a2a,gil=0xb9c0c4,cal=0x4a3a3a,sti=0x9aa0a2,cin=0xb9c0c4},taranta={cam=0xf1ebe0,gil=0xf1ebe0,cal=0xd8cbb8,sti=d.pel,cin=0xf1ebe0,gonf=1.4},
		catene={cam=0x8d8674,gil=0x97907c,cal=0x6a6250,sti=0x3a3028,cin=0x3a3734,gonf=1.05},pastore={cam=0xd8ccb2,gil=0xcdbf9f,cal=0x5a4a38,sti=0x6a5638,cin=0x6a5638},marinaio={cam=0xe4dccb,gil=0xe4dccb,cal=0x2f3f52,sti=0x2a211c,cin=0xe4dccb,gonf=1.02}}.get(S.eq.busto,{}),true)
	return d
static func vesti(s:Skeleton3D,mi:MeshInstance3D,S):
	var k:="brigante "+chiave(S)
	if not fatti.has(k):
		for q in fatti.keys(): if str(q).begins_with("brigante ") and fatti.size()>40: fatti.erase(q)
		fatti[k]=Corpo.new(s,"brigante",S).crea()
	mi.mesh=fatti[k]; mi.material_override.set_shader_parameter("pelle",Color.hex((PELLI[S.asp.pelle]<<8)|255))
func v_brigante():
	var A:Dictionary=S_.asp; var ti:=C(TINTE[A.tinta]); var ch:=C(CHIOME[A.cap]); call("_b_"+S_.eq.busto,ti); var co:bool=S_.eq.testa in ["elmo","cappuccio"]
	if A.chioma!=3 and S_.eq.testa!="cappuccio":
		g.tubo([[Vector3(0,1.59,-.055),Vector3(0,0,.045),Vector3(.062,0,0),ch,H],[Vector3(0,1.66,-.03),Vector3(0,0,.075),Vector3(.083,0,0),ch,H],[Vector3(0,1.75,-.02),Vector3(0,0,.085),Vector3(.082,0,0),ch,H]],9)
		if A.chioma==1: capelli(ch,1.22,.08,not co)
		elif A.chioma==2: capelli(ch,1.6,.08,not co); g.sasso(T(0,1.7,-.145).scaled_local(Vector3(.05,.052,.045)),ch,1,.12,1,H); g.sasso(T(0,1.7,-.115).scaled_local(Vector3(.034,.034,.02)),ti,0,0,1,H)
		elif S_.eq.testa in ["fazzoletto","corona"]: capelli(ch,1.6,.08,false)
	if A.barba==1: barba(ch)
	elif A.barba==2: g.scatola(T(0,1.637,.114),Vector3(.085,.017,.022),ch,H); for s in [-1,1]: g.scatola(T(s*.048,1.63,.106,0,0,-s*.5),Vector3(.03,.013,.02),ch,H,.5)
	elif A.barba==3: barba(ch,2.6)
	call("_t_"+S_.eq.testa,ti)
	if Robe.bevuta!="": _acqua(Robe.bevuta)
	if S_.npc.get("coda",0)==1: _coda()
	elif Robe.addosso(S_).has("stella"): _stella()
func _acqua(k:String): # quello che spunta a chi ha bevuto alle fonti della foresta
	for s in [-1,1]:
		match k:
			"capretto": g.tubo([[Vector3(s*.045,1.79,.05),Vector3(.02,0,0),Vector3(0,0,.02),C(0x3a2c26),H],[Vector3(s*.07,1.95,.02),Vector3(.014,0,0),Vector3(0,0,.014),C(0x5a463a),H],[Vector3(s*.085,2.07,-.06),Vector3(.003,0,0),Vector3(0,0,.003),C(0x3a2c26),H]],6)
			"cane": g.tubo([[Vector3(s*.09,1.78,0),Vector3(.012,0,0),Vector3(0,0,.04),C(0x8a6844),H],[Vector3(s*.15,1.74,.01),Vector3(.014,0,0),Vector3(0,0,.05),C(0x7a5a3a),H],[Vector3(s*.165,1.62,.02),Vector3(.006,0,0),Vector3(0,0,.02),C(0x6a4c30),H]],6)
			"belva": g.cono(T(s*.07,1.83,-.02,0,0,-s*.3),.045,.0,.14,C(0x3a2a26),4,H); g.cono(T(s*.022,1.615,.125,PI),.008,.0,.05,C(0xf0e8d4),4,H)
	if k!="capretto": for i in 4: g.tubo([[Vector3(sin(i*1.2)*.02,1.0-.1*i,-.14-.09*i),Vector3(.035,0,0),Vector3(0,.035,0),C(0x8a6844 if k=="cane" else 0x3a2a26),w({pelvis=1})],[Vector3(sin(i*1.2+1.2)*.02,.9-.1*i,-.23-.09*i),Vector3(.035 if i<3 else .004,0,0),Vector3(0,.035 if i<3 else .004,0),C(0x7a5a3a if k=="cane" else 0x2a1e1c),w({pelvis=1})]],6)
func _coda(): # la coda d'asino in fronte
	var k:=C(0x9a8674); var n:=C(0x3a2c28); g.tubo([[Vector3(0,1.7,.1),Vector3(.036,0,0),Vector3(0,.034,0),k,H],[Vector3(0,1.7,.17),Vector3(.03,0,0),Vector3(0,.028,.008),k,H],[Vector3(.012,1.68,.225),Vector3(.026,0,0),Vector3(0,.014,.022),k,H],[Vector3(.03,1.62,.245),Vector3(.023,0,0),Vector3(0,0,.023),k,H],[Vector3(.045,1.55,.235),Vector3(.026,0,0),Vector3(0,0,.026),n,H],[Vector3(.05,1.49,.23),Vector3(.05,0,0),Vector3(0,0,.046),n,H],[Vector3(.05,1.38,.232),Vector3(.004,0,0),Vector3(0,0,.004),n,H]],7)
func _stella(): # la stella della Baborca, sopra la fronte
	for i in 6: var a:=i*TAU/6; g.cono(T(sin(a)*.022,1.796+cos(a)*.022,.128,0,0,-a),.011,0,.04,C(0xfff0c0),4,H)
	g.sasso(T(0,1.796,.13).scaled_local(Vector3(.018,.018,.012)),C(0xffffff),0,0,1,H)
func _t_cappellaccio(ti:Color):
	var neri:=C(0x171216); var hh:=func(y,r,z,k): return [Vector3(0,y,z),Vector3(0,(-.05 if r>.12 else 0.0)*r,r*1.04),Vector3(r,0,0),k,H]
	g.tubo([hh.call(1.748,.1,-.004,neri),hh.call(1.742,.215,-.004,neri),hh.call(1.757,.218,-.004,neri),hh.call(1.768,.104,-.004,ti),hh.call(1.8,.101,-.006,neri),hh.call(1.88,.085,-.014,neri),hh.call(1.925,.055,-.02,neri)],14)
	g.tubo([[Vector3(-.1,1.78,-.03),Vector3(0,0,.006),Vector3(.004,0,0),C(0xd8cbb0),H],[Vector3(-.13,1.9,-.08),Vector3(0,0,.024),Vector3(.004,0,0),C(0xc4b694),H],[Vector3(-.135,2.02,-.17),Vector3(0,0,.02),Vector3(.003,0,0),ti,H],[Vector3(-.12,2.08,-.24),Vector3(0,0,.003),Vector3(.002,0,0),ti,H]],4)
func _t_coppola(_ti:Color):
	var k:=C(0x6a5a44); var k2:=C(0x54472f); g.tubo([R(Vector3(0,1.752,-.004),.094,.112,k2),R(Vector3(0,1.775,-.004),.097,.116,k2),R(Vector3(0,1.795,-.012),.122,.142,k),R(Vector3(0,1.83,-.016),.108,.128,k),R(Vector3(0,1.852,-.01),.05,.07,k)],12)
	g.tubo([[Vector3(0,1.762,.08),Vector3(.085,0,0),Vector3(0,.011,0),k2,H],[Vector3(0,1.75,.15),Vector3(.075,0,0),Vector3(0,.008,0),k2,H],[Vector3(0,1.742,.178),Vector3(.035,0,0),Vector3(0,.005,0),k2,H]],6); g.sasso(T(0,1.856,-.01).scaled_local(Vector3.ONE*.014),k2,0,0,1,H)
func _t_fazzoletto(ti:Color):
	g.tubo([R(Vector3(0,1.725,-.004),.092,.113,ti),R(Vector3(0,1.77,-.006),.092,.112,ti),R(Vector3(0,1.815,-.012),.074,.092,ti.lightened(.06)),R(Vector3(0,1.84,-.014),.03,.04,ti)],11)
	for s in [-1,1]: g.tubo([[Vector3(s*.012,1.73,-.115),Vector3(.022,0,0),Vector3(0,.02,0),ti,H],[Vector3(s*.05,1.66,-.17),Vector3(.026,0,0),Vector3(0,.006,.006),ti,H],[Vector3(s*.07,1.58,-.18),Vector3(.004,0,0),Vector3(0,.004,0),ti.darkened(.15),H]],4)
func _t_elmo(_ti:Color):
	var A:=C(0x9aa0a2); var O:=C(0xc99a45); g.tubo([R(Vector3(0,1.72,-.004),.103,.12,O),R(Vector3(0,1.75,-.004),.103,.12,A),R(Vector3(0,1.83,-.01),.083,.098,A),R(Vector3(0,1.9,-.012),.036,.042,O),R(Vector3(0,1.98,-.012),.006,.006,O)],8,true,true,0,.1)
	for s in [-1,1]: g.scatola(T(s*.09,1.66,.02),Vector3(.016,.11,.07),A,H,.7)
	g.scatola(T(0,1.685,.13),Vector3(.02,.09,.014),A,H)
func _t_cappuccio(_ti:Color):
	var k:=C(0x5d4b39); g.tubo([[Vector3(0,1.47,-.03),Vector3(0,0,.13),Vector3(.15,0,0),k,w({spine_03=1})],[Vector3(0,1.54,-.04),Vector3(0,0,.1),Vector3(.1,0,0),k,w({spine_03=.4,neck_01=.6})]],11,false,false)
	var L:=[]; for i in 9: var a:=lerpf(-2.25,2.25,i/8.0); L.append(a)
	for r in [[.112,.13,.045],[.118,.12,-.05]]: # due giri aperti davanti
		var P:=func(q,z): return Vector3(sin(q)*r[0],1.69+cos(q)*r[1],z)
		for i in 8: var a:float=L[i]; var b:float=L[i+1]; g.tubo([[P.call(a,r[2]),Vector3(0,0,.052),Vector3(sin(a),cos(a),0)*.012,k,H],[P.call(b,r[2]),Vector3(0,0,.052),Vector3(sin(b),cos(b),0)*.012,k,H]],4)
	g.tubo([R(Vector3(0,1.57,-.075),.085,.05,k),R(Vector3(0,1.7,-.085),.1,.06,k),R(Vector3(0,1.8,-.08),.07,.05,k),R(Vector3(0,1.8,-.17),.015,.02,k.darkened(.1))],8)
func _t_corona(ti:Color):
	for i in 16: var a:=TAU*i/16; g.sasso(T(sin(a)*.094,1.765+.008*(i%2),cos(a)*.113-.006,i,a).scaled_local(Vector3(.026,.02,.018)),C([0x4f6a35,0x6a7f3f,0x3f5a2c][i%3]),0,.2,i,H)
	for q in [[.5,ti],[-.4,C(0xd9a53a)],[1.3,C(0x2f5f8f)],[-1.2,ti]]: g.sasso(T(sin(q[0])*.1,1.782,cos(q[0])*.12-.006).scaled_local(Vector3.ONE*.022),q[1],1,.1,1,H)
	for i in 6: var x:=-.075+i*.03; var k:Color=[ti,C(0xd9a53a),C(0x2f5f8f)][i%3]; g.tubo([[Vector3(x,1.75,-.105),Vector3(.009,0,0),Vector3(0,0,.004),k,H],[Vector3(x*1.3,1.56,-.15),Vector3(.01,0,0),Vector3(0,0,.004),k,w({Head=.5,spine_03=.5})],[Vector3(x*1.5,1.34-.03*(i%2),-.165),Vector3(.009,0,0),Vector3(0,0,.003),k,w({spine_03=1})]],4)
func _tracolla():
	for i in 9:
		var u:=i/8.0; g.scatola(T(lerpf(-.13,.13,u),lerpf(1.4,1.08,u),.108+.022*sin(u*PI),0,0,.72),Vector3(.045,.062,.014),C(0x6b4426),w({spine_03=1-u,spine_01=u+.001}))
		if i%2: g.scatola(T(lerpf(-.13,.13,u),lerpf(1.4,1.08,u),.12+.022*sin(u*PI),0,0,.72),Vector3(.014,.03,.014),C(0xd2a04a),w({spine_03=1-u,spine_01=u+.001}))
	g.scatola(T(-.05,1.045,.105),Vector3(.05,.05,.02),C(0xd2a04a),w({spine_01=1}))
func _b_giubba(ti:Color): gonna(C(0x2c1d1d),C(0x2c1d1d),1.03,.69,Vector2(.165,.128),Vector2(.21,.178),{n=14,f=4,spacco=true}); fazzoletto(0,ti); _tracolla()
func _b_saio(_ti:Color):
	gonna(C(0x5d4b39),C(0x4d3e30),1.05,.2,Vector2(.165,.135),Vector2(.27,.25),{n=16,f=7,pieghe=.06}); asta(Vector3(.09,1.04,.12),Vector3(.1,.55,.16),.012,C(0xcdb98c),w({pelvis=1})); for y in [.6,.7,.8]: g.sasso(T(.098,y,.155).scaled_local(Vector3.ONE*.018),C(0xcdb98c),0,0,1,w({pelvis=1}))
	g.tubo([Y(1.4,.2,.15,-.02,C(0x54432f),{spine_03=1}),Y(1.47,.15,.12,-.03,C(0x54432f),{spine_03=1}),Y(1.52,.085,.085,-.02,C(0x54432f),{spine_03=.5,neck_01=.5})],11)
func _b_corazza(ti:Color):
	var A:=C(0xb9c0c4); var N:=C(0x8d9498); var O:=C(0xc99a45); gonna(ti.darkened(.2),O,1.03,.66,Vector2(.165,.13),Vector2(.225,.195),{n=16,f=4,pieghe=.09}); fazzoletto(0,ti)
	g.tubo([Y(1.03,.172,.137,-.02,O,{pelvis=.5,spine_01=.5}),Y(1.09,.166,.132,-.018,N,{spine_01=1}),Y(1.2,.182,.147,-.013,A,{spine_02=1}),Y(1.33,.208,.166,-.012,A,{spine_03=1}),Y(1.42,.2,.15,-.025,A,{spine_03=1}),Y(1.47,.14,.115,-.03,O,{spine_03=1})],12)
	for i in 8: var a:=TAU*i/8; g.scatola(T(sin(a)*.035,1.32+cos(a)*.035,.158,0,0,-a),Vector3(.018,.034,.012),O,w({spine_03=1}),.5)
	for s in [-1,1]: var L:="l" if s>0 else "r"; g.sasso(T(s*.24,1.475,-.05).scaled_local(Vector3(.11,.07,.11)*K),A,1,0,0,w({("upperarm_"+L):1})); g.sasso(T(s*.24,1.52,-.05).scaled_local(Vector3.ONE*.03),O,0,0,0,w({("upperarm_"+L):1})); g.scatola(T(s*.09,.475,.075),Vector3(.09,.1,.03),A,w({("calf_"+L):.5,("thigh_"+L):.5}),.7)
func _b_taranta(ti:Color):
	gonna(C(0xf1ebe0),ti,1.04,.72,Vector2(.16,.125),Vector2(.235,.21),{n=16,f=4,pieghe=.09}); g.tubo([Y(.99,.17,.135,-.025,ti,{pelvis=.7,spine_01=.3}),Y(1.07,.165,.13,-.018,ti,{pelvis=.3,spine_01=.7})],11)
	for q in [[.1,.62],[.14,.7]]: g.tubo([[Vector3(q[0],1.02,.12),Vector3(.025,0,0),Vector3(0,0,.006),ti,w({pelvis=1})],[Vector3(q[0]+.03,q[1],.2),Vector3(.03,0,0),Vector3(0,0,.005),ti,w({pelvis=.6,thigh_l=.4})]],4)
func _b_catene(ti:Color):
	gonna(C(0x8d8674),C(0x6d6756),1.03,.78,Vector2(.163,.13),Vector2(.19,.165),{n=12,f=3,frangia=.05}); fazzoletto(0,ti)
	for i in 18: var a:=TAU*i/18; toro(T(sin(a)*.182*K,1.0+.012*sin(a*2),cos(a)*.142*K-.025,PI/2*(i%2),a,0),.02,.006,6,C(0x3a3734),w({pelvis=.8,spine_01=.2}))
	for i in 6: toro(T(.13,.97-i*.034,.115+.004*i,PI/2*(i%2),.4),.019,.006,6,C(0x3a3734),w({pelvis=1}))
	for y in [1.16,1.26,1.36]: g.scatola(T(.07,y,.128),Vector3(.09,.014,.012),C(0x5a5448),w({spine_02=1}))
func _b_pastore(ti:Color):
	gonna(C(0x5a4a38),C(0x5a4a38),1.03,.74,Vector2(.163,.13),Vector2(.2,.17),{n=14,f=3}); fazzoletto(0,ti)
	for r in 5:
		for i in 15: var a:=TAU*(i+.5*(r%2))/15; var y:=1.44-r*.085; if absf(wrapf(a,-PI,PI))<.3: continue
		else: g.sasso(T(sin(a)*(.2-.006*r)*K,y,cos(a)*(.142)*K-.02,i,a).scaled_local(Vector3(.048,.056,.036)),C([0xd8ccb0,0xc4b592,0xb5a47e][(i+r)%3]),0,.3,i+r*20,w({("spine_03" if r<2 else "spine_02" if r<4 else "spine_01"):1}))
	for s in [-1,1]: g.sasso(T(s*.235,1.475,-.055).scaled_local(Vector3(.085,.055,.085)),C(0xcdbf9f),1,.2,s+3,w({("upperarm_"+("l" if s>0 else "r")):.7,"spine_03":.3}))
	g.scatola(T(-.13,.98,.09,0,-.5),Vector3(.1,.13,.05),C(0x6a4a2c),w({pelvis=1}),.9)
func _b_marinaio(ti:Color):
	for y in [1.13,1.19,1.25,1.31,1.37]: g.tubo([Y(y-.012,(.17+.03*(y-1.1)*4)*(.86 if D0.has("donna") else 1.0),.137,-.012,C(0x2f5f8f),{spine_02=1} if y<1.3 else {spine_03=1}),Y(y+.012,(.172+.03*(y-1.1)*4)*(.86 if D0.has("donna") else 1.0),.138,-.013,C(0x2f5f8f),{spine_02=1} if y<1.3 else {spine_03=1})],12)
	g.tubo([Y(.98,.168,.134,-.028,ti,{pelvis=.8,spine_01=.2}),Y(1.06,.162,.128,-.018,ti,{pelvis=.3,spine_01=.7})],11); fazzoletto(0,ti)
func barba(k:Color,l:=1.0):
	g.scatola(T(0,1.578-.02*(l-1),.085,.25),Vector3(.075,.055*l,.05),k,H,1.25); g.scatola(T(0,1.636,.112),Vector3(.075,.014,.022),k,H)
	for s in [-1,1]: g.scatola(T(s*.062,1.61,.055,0,0,s*.1),Vector3(.02,.09,.05),k,H)
func fazzoletto(h:int,k2=null):
	var k:Color=k2 if k2!=null else C(h)
	g.tubo([Y(1.455,.1,.105,-.02,k,{spine_03=1}),Y(1.49,.088,.092,-.015,k.lightened(.05),{spine_03=.8,neck_01=.2}),Y(1.53,.066,.07,-.008,k,{neck_01=1})],10); g.scatola(T(0,1.41,.115*K,-.15,0,.785),Vector3(.1,.1,.02),k,w({spine_03=1}))
func v_pietra():
	gonna(c.cal,c.cal,1.03,.73,Vector2(.165,.128),Vector2(.219,.188),{n=14,f=4}); rete(8); denti(20)
	g.tubo([R(Vector3(0,1.735,-.005),.092,.112,C(0x8f9c9a)),R(Vector3(0,1.775,-.01),.095,.115,C(0x7e8c8b)),R(Vector3(0,1.84,-.03),.07,.08,C(0x7e8c8b)),R(Vector3(.02,1.88,-.08),.03,.03,C(0x7e8c8b))],9,true,true,.05)
func denti(n:int):
	for i in n: var a:=g.rng.randf()*TAU; var y:=g.rng.randf_range(.95,1.42); g.sasso(T(sin(a)*.18*K,y,cos(a)*.125*K-.02,a).scaled_local(Vector3.ONE*g.rng.randf_range(.012,.028)),[C(0xf4eee0),C(0x7f8f86),C(0xa9b3a6)][i%3],0,.2,i,w({("spine_03" if y>1.25 else "spine_01"):1}))
	for i in 5: g.sasso(T(g.rng.randf_range(-.16,.16)*K,1.03,.12*K).scaled_local(Vector3.ONE*.024),C(0xb06a34),0,0,0,w({pelvis=1}))
func v_pizzomunno():
	gonna(c.cal,c.cal,1.03,.73,Vector2(.165,.128),Vector2(.219,.188),{n=14,f=4}); rete(11); denti(46)
	for i in 13: var a:=lerpf(-1.25,1.25,i/12.0); var l:=.2-.09*absf(a); g.tubo([R(Vector3(sin(a)*.068,1.625,.02+cos(a)*.075),.018,.018,c.gil),R(Vector3(sin(a)*.06,1.625-l*.6,.045+cos(a)*.085),.015,.016,c.gil),R(Vector3(sin(a)*.035,1.625-l,.06+cos(a)*.07),.004,.004,c.gil)],4)
	for i in 26:
		var a:=TAU*i/26.0; if cos(a)>.62: continue
		g.tubo([R(Vector3(sin(a)*.05,1.815,cos(a)*.06-.01),.02,.02,c.cam),R(Vector3(sin(a)*.095,1.73,cos(a)*.115-.015),.02,.02,c.cam),R(Vector3(sin(a)*.1,1.6-.05*(i%3),cos(a)*.11-.03),.006,.006,c.cam)],4)
	for s in [-1,1]:
		for i in 4: g.sasso(T(s*(.17+i*.03),1.5-i*.028,-.06,i,s*i).scaled_local(Vector3(.1,.05,.105)*(1-i*.1)),c.cam,1,.2,i+s*9,w({("upperarm_"+("l" if s>0 else "r")):.6,("clavicle_"+("l" if s>0 else "r")):.4}))
func segno(k:String): # quello che una variante ha addosso in piu'
	var sp:=w({spine_03=1}); var pe:=w({pelvis=1})
	match k:
		"capperi","foglie":
			var V:=[C(0x6f8a4a),C(0x8aa05a),C(0x55703c)] if k=="capperi" else [C(0x6a7a34),C(0x8a6a2a),C(0x4f6430)]
			for i in 26: var a:=g.rng.randf()*TAU; var y:=g.rng.randf_range(1.22,1.5); g.sasso(T(sin(a)*.21*K,y,cos(a)*.15*K-.03,i,a).scaled_local(Vector3(.06,.018,.045)),V[i%3],0,.25,i,sp)
			for i in 9: var a:=i*.7; g.sasso(T(sin(a)*.13,1.8+.03*(i%3),cos(a)*.13,i,a).scaled_local(Vector3(.055,.016,.04)),V[i%3],0,.25,i,H)
			if k=="capperi": for i in 5: var a:=i*1.3; g.sasso(T(sin(a)*.17*K,1.44,cos(a)*.15*K).scaled_local(Vector3.ONE*.026),C(0xf0e6f0),1,0,0,sp)
		"sacco":
			g.sasso(T(-.2*K,.98,.08).scaled_local(Vector3(.12,.16,.13)),C(0xb09a6c),1,.12,3,pe); asta(Vector3(-.2*K,1.1,.06),Vector3(.13,1.48,.05),.018,C(0x6a5232),sp,-1,4)
			for i in 7: g.sasso(T(-.2*K+.02*(i%3),1.12,.06+.02*(i%4)).scaled_local(Vector3.ONE*.022),C(0xe0c060),0,0,i,pe)
		"alghe": alghe(20,0x4f7a5c); for i in 6: var a:=i*TAU/6; g.sasso(T(sin(a)*.19*K,1.2+.05*(i%3),cos(a)*.14*K).scaled_local(Vector3(.035,.035,.02)),C(0xd8cfc0),0,.2,i,w({spine_01=1}))
		"rete": rete(7,0xb09a6a); for i in 7: var a:=i*TAU/7; g.sasso(T(sin(a)*.24*K,1.14,cos(a)*.19*K-.02).scaled_local(Vector3.ONE*.03),C(0xb07a42),1,0,0,w({spine_02=1}))
		"lampada":
			var p:=Vector3(-.24*K,.98,.1); g.tubo([[p+Vector3(0,-.11,0),Vector3(.065,0,0),Vector3(0,0,.065),C(0x2c2622),pe],[p+Vector3(0,-.07,0),Vector3(.06,0,0),Vector3(0,0,.06),C(0x2c2622),pe]],8); g.sasso(T(p.x,p.y,p.z).scaled_local(Vector3(.045,.07,.045)),Color(1,.8,.4,0),1,0,0,pe)
			g.tubo([[p+Vector3(0,.07,0),Vector3(.07,0,0),Vector3(0,0,.07),C(0x2c2622),pe],[p+Vector3(0,.13,0),Vector3(.02,0,0),Vector3(0,0,.02),C(0x2c2622),pe]],8); for i in 4: var a:=i*TAU/4; asta(p+Vector3(sin(a)*.06,-.07,cos(a)*.06),p+Vector3(sin(a)*.06,.07,cos(a)*.06),.008,C(0x2c2622),pe,-1,4)
		"palla":
			var ca:=w({calf_r=1}); toro(T(-.09*K,.16,-.01,PI/2),.075,.018,10,C(0x3a3734),ca); for i in 5: toro(T(-.13*K-.045*i,.13-.012*i,-.05,0,PI/2*(i%2)),.028,.009,6,C(0x4a4642),ca)
			g.sasso(T(-.4*K,.11,-.06).scaled_local(Vector3.ONE*.11),C(0x35322f),2,0,0,ca)
		"mattoni": for i in 12: var a:=g.rng.randf()*TAU; var y:=g.rng.randf_range(1.05,1.46); g.scatola(T(sin(a)*.2*K,y,cos(a)*.15*K-.03,0,a,g.rng.randf_range(-.4,.4)),Vector3(.11,.05,.05),[C(0xb08a6a),C(0xd8d0c0),C(0xa87a5c)][i%3],sp if y>1.25 else w({spine_01=1}),.9)
		"stola":
			for s in [-1,1]:
				for i in 7: var u:=i/6.0; g.scatola(T(s*lerpf(.1,.085,u)*K,lerpf(1.46,.72,u),(.13+.07*u)*K),Vector3(.065,.14,.014),C(0xd8b45a) if i%3==2 else C(0xb3261e),w({spine_03=maxf(0,1-u*2)+.001,pelvis=minf(1,u*2)+.001}))
		"croce": g.scatola(T(0,1.24,.155*K),Vector3(.03,.17,.016),C(0xc9a04a),w({spine_02=1})); g.scatola(T(0,1.27,.157*K),Vector3(.1,.03,.016),C(0xc9a04a),w({spine_02=1}))
		"nastri":
			var V:=[C(0xb3261e),C(0x2f6f8f),C(0xd0a040),C(0x4a7a3a)]; for s in [-1,1]: for i in 4: asta(Vector3(s*(.2+.012*i),1.5,-.06+.03*i),Vector3(s*(.27+.02*i),1.14-.05*(i%2),-.1+.06*i),.016,V[i],w({("upperarm_l" if s>0 else "upperarm_r"):.5,"spine_03":.5}),.004,4)
func v_contadino():
	bretelle(C(0x3f2c22)); gonna(c.cal,c.cal.darkened(.1),1.0,.76,Vector2(.15,.12),Vector2(.185,.15),{n=12,f=3,frangia=.05}); var P:=C(0xc9a85e); var P2:=C(0xb8924a)
	g.tubo([R(Vector3(0,1.742,0),.1,.115,P),R(Vector3(.005,1.735,.0),.27,.27,P2),R(Vector3(.005,1.75,.0),.262,.262,P),R(Vector3(0,1.765,-.004),.112,.125,C(0x5a3526)),R(Vector3(0,1.79,-.004),.108,.12,P),R(Vector3(0,1.87,-.01),.09,.098,P2),R(Vector3(0,1.9,-.01),.05,.055,P)],14,true,true,.035)
	for i in 9: var a:=g.rng.randf()*TAU; asta(Vector3(sin(a)*.255,1.745,cos(a)*.255),Vector3(sin(a)*.33,1.70+g.rng.randf()*.08,cos(a)*.33),.005,P,H,.001,3) # paglia che esce
	for i in 9: # rami secchi che gli crescono addosso
		var s:=1 if i%2 else -1; var p:=w({spine_03=1}); var a:=Vector3(s*g.rng.randf_range(.04,.17),g.rng.randf_range(1.3,1.47),-.1); var b:=a+Vector3(s*g.rng.randf_range(.05,.2),g.rng.randf_range(.1,.26),-g.rng.randf_range(.05,.2)); asta(a,b,.014,c.pel,p,.009); var d:=b+Vector3(s*.08,.12,-.02); asta(b,d,.009,c.pel,p,.002,4)
		if i%2: g.sasso(T(d.x,d.y,d.z,i).scaled_local(Vector3(.05,.02,.035)),C(0x8d9a80),0,.2,i,p)
func v_pescatore():
	for i in 4: g.tubo([Y(1.40-i*.085,[.203,.2,.182,.168][i],[.134,.137,.128,.121][i],-.018,C(0x2f5f8f),{spine_03=1-i*.3,spine_01=i*.3+.001}),Y(1.365-i*.085,[.202,.192,.174,.163][i],[.136,.135,.124,.121][i],-.014,C(0x2f5f8f),{spine_03=1-i*.3,spine_01=i*.3+.001})],12)
	var K1:=C(0xb3261e); g.tubo([R(Vector3(0,1.725,-.004),.088,.108,C(0x8a1c16)),R(Vector3(0,1.76,-.006),.09,.11,K1),R(Vector3(-.01,1.84,-.02),.07,.082,K1),R(Vector3(-.05,1.9,-.05),.045,.05,K1),R(Vector3(-.12,1.88,-.08),.03,.03,K1),R(Vector3(-.16,1.8,-.09),.014,.014,C(0xe8dccb))],9)
	barba(C(0xaeb5ab),1.5); alghe(9); g.tubo([Y(1.03,.166,.13,-.022,c.fas,{pelvis=.6,spine_01=.4}),Y(.985,.172,.134,-.024,c.fas,{pelvis=1})],12)
func v_galeotto():
	var M:=C(0x46423e); gonna(C(0x6b6256),C(0x574f45),1.02,.62,Vector2(.16,.125),Vector2(.23,.19),{n=14,f=5,frangia=.09})
	g.tubo([R(Vector3(0,1.55,.02),.075,.085,M),R(Vector3(0,1.6,.018),.088,.108,M),R(Vector3(0,1.72,.012),.094,.116,M),R(Vector3(0,1.8,.0),.078,.095,M),R(Vector3(0,1.84,-.005),.03,.04,M)],8,true,true,.0,.25)
	g.scatola(T(0,1.69,.118),Vector3(.13,.022,.03),C(0x0b080b),H)
	for s in [-1,1]: g.scatola(T(s*.032,1.69,.13),Vector3(.024,.014,.014),Color(0,0,0,0),H)
	for i in 4: g.scatola(T((i-1.5)*.03,1.6,.118),Vector3(.009,.05,.02),C(0x0b080b),H)
	g.tubo([Y(1.485,.075,.08,-.02,M,{neck_01=1}),Y(1.525,.075,.08,-.012,M,{neck_01=1})],10)
	for i in 5: toro(T(0,1.455-i*.045,.10+i*.006,0,PI/2*(i%2)),.02,.006,6,M,w({spine_03=1}))
	for i in 4: g.scatola(T(0,1.38-i*.055,.112-i*.003),Vector3(.2-i*.02,.014,.02),C(0xa99c86),w({spine_03=1-i*.2,spine_01=i*.2+.001}))
func v_frate():
	gonna(c.gil,C(0x3a281c),1.05,.09,Vector2(.16,.125),Vector2(.27,.25),{n=16,f=9,pieghe=.045})
	g.tubo([Y(1.5,.11,.12,-.03,c.sti,{spine_03=.7,neck_01=.3}),Y(1.42,.2,.15,-.035,C(0x3a281c),{spine_03=1}),Y(1.35,.235,.165,-.03,C(0x3a281c),{spine_03=1})],12)
	g.tubo([R(Vector3(0,1.5,.02),.1,.1,C(0x3a281c),w({neck_01=1})),R(Vector3(0,1.6,.0),.118,.128,c.gil),R(Vector3(0,1.72,-.012),.122,.135,c.gil),R(Vector3(0,1.82,-.03),.095,.11,c.gil),R(Vector3(0,1.88,-.075),.045,.055,C(0x3a281c)),R(Vector3(0,1.9,-.12),.012,.014,C(0x3a281c))],10,true,true,.02)
	g.scatola(T(0,1.67,.102),Vector3(.15,.17,.06),C(0x070508),H,.8)
	for s in [-1,1]: g.scatola(T(s*.034,1.69,.136),Vector3(.026,.015,.012),Color(0,0,0,0),H)
	g.scatola(T(0,1.6,.132),Vector3(.06,.09,.02),C(0xb5a88f),H,1.3); asta(Vector3(.09,1.03,.11),Vector3(.1,.52,.2),.012,c.fas,w({pelvis=.4,thigh_l=.6}))
	for i in 3: g.sasso(T(.095,.9-i*.13,.13+i*.025).scaled_local(Vector3.ONE*.02),c.fas,0,0,0,w({pelvis=.5,thigh_l=.5}))
func v_schermidore():
	fascia_testa(C(0xb8241a)); capelli(C(0x17121a),1.6,.08,false); barba(C(0x17121a),.7); g.scatola(T(0,1.36,.103,-.1),Vector3(.07,.2,.02),c.pel,w({spine_03=1}),1.7)
	asta(Vector3(-.15,1.02,.05),Vector3(-.19,.62,.1),.03,c.fas,w({pelvis=.4,thigh_r=.6}),.022,4); asta(Vector3(-.13,1.02,.08),Vector3(-.13,.7,.14),.026,c.fas,w({pelvis=.4,thigh_r=.6}),.018,4)
func v_fantoccio():
	var O:=C(0xc99a45); gonna(c.cam,C(0x46607a),1.04,.12,Vector2(.16,.125),Vector2(.29,.26),{n=14,f=8,pieghe=.06}); gonna(O,O,1.05,.98,Vector2(.163,.128),Vector2(.17,.134),{n=14,f=1})
	var hz:=-.09; toro(T(0,1.72,hz),.2,.014,20,O,H) # raggiera del santo
	for i in 16: var a:=TAU*i/16; var d:=Vector3(sin(a),cos(a),0); asta(Vector3(0,1.72,hz)+d*.2,Vector3(0,1.72,hz)+d*(.31 if i%2 else .26),.018,O,H,.001,4)
	capelli(C(0x7a5a3a),1.42,.08,false); g.tubo([Y(1.47,.17,.13,-.035,O,{spine_03=1}),Y(1.42,.2,.142,-.03,O,{spine_03=1})],12)
	for q in [[.05,1.36,.55,.24],[-.06,1.25,-.5,.2],[.02,1.16,.9,.13]]: g.scatola(T(q[0],q[1],.118,0,0,q[2]),Vector3(.009,q[3],.012),C(0x20140f),w({spine_03=.5,spine_01=.5})) # crepe della cartapesta
	g.scatola(T(.035,1.72,.1,0,0,.35),Vector3(.007,.12,.016),C(0x20140f),H)
func v_bandista():
	var O:=C(0xd0a24a); g.tubo([R(Vector3(0,1.745,-.004),.092,.112,O),R(Vector3(0,1.765,-.004),.094,.114,c.cam),R(Vector3(0,1.86,-.006),.1,.12,c.cam),R(Vector3(0,1.875,-.006),.092,.11,O)],12); g.scatola(T(0,1.742,.125,.25),Vector3(.15,.012,.08),C(0x14101a),H)
	g.tubo([R(Vector3(0,1.85,.1),.012,.012,C(0xb3261e)),R(Vector3(0,1.95,.1),.03,.03,C(0xb3261e)),R(Vector3(0,2.04,.08),.006,.006,C(0xb3261e))],6); g.scatola(T(0,1.637,.115),Vector3(.13,.022,.025),C(0x2a1c18),H)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; g.tubo([[Vector3(s*.2,1.515,-.06),Vector3(0,0,.085),Vector3(.075,0,0),O,w({("upperarm_"+L):.5,("clavicle_"+L):.5})],[Vector3(s*.2,1.535,-.06),Vector3(0,0,.07),Vector3(.06,0,0),O,w({("upperarm_"+L):.5,("clavicle_"+L):.5})]],10)
		for i in 7: var a:=TAU*i/7; asta(Vector3(s*.2+sin(a)*.072,1.515,-.06+cos(a)*.08),Vector3(s*.2+sin(a)*.08,1.46,-.06+cos(a)*.09),.007,O,w({("upperarm_"+L):.6,("clavicle_"+L):.4}))
		for i in 4: g.sasso(T(s*.06*K,1.41-i*.08,.137*K).scaled_local(Vector3.ONE*.015),O,0,0,0,w({spine_03=1-i*.25,spine_01=i*.25+.001}))
	var p:=w({spine_01=1}); var D:=func(x,r,k): return [Vector3(x,1.06,.40),Vector3(0,r*.86,0),Vector3(0,0,r*.86),k,p] # la grancassa, appesa davanti
	g.tubo([D.call(-.19,.27,C(0xf0e4cc)),D.call(-.185,.295,C(0xe0b25c)),D.call(-.14,.295,C(0xe0b25c)),D.call(-.14,.28,C(0xb3261e)),D.call(.14,.28,C(0xb3261e)),D.call(.14,.295,C(0xe0b25c)),D.call(.185,.295,C(0xe0b25c)),D.call(.19,.27,C(0xf0e4cc))],16)
	for s in [-1,1]: asta(Vector3(s*.17,1.25,.3),Vector3(s*.14,1.5,.02),.016,C(0xe8dccb),w({spine_03=1}))
func tessere(n:int,y0:float,y1:float,rx:float,rz:float,P:Array):
	for i in n:
		var u:=float(i)/n; var a:=u*TAU*5.3; var y:=lerpf(y0,y1,u); var f:=1.0-.13*sin(clampf((1.3-y)/.3,0,1)*PI)
		g.scatola(T(sin(a)*rx*K*f,y,cos(a)*rz*K*f-.02,0,a),Vector3(.045,.045,.012),C(P[i%P.size()]),w({("spine_03" if y>1.27 else "spine_01" if y>1.05 else "pelvis"):1}),.85)
func v_musiva():
	var O:=C(0xc98a34); gonna(C(0x8f2f1f),O,1.04,.6,Vector2(.163,.128),Vector2(.23,.2),{n=14,f=5,righe=C(0xa5402a)}); tessere(84,1.44,1.0,.197,.138,[0xe6d9ba,0x8f2f1f,0xc98a34,0x2c2a30,0x5f7350,0xe6d9ba])
	g.tubo([R(Vector3(0,1.755,-.003),.094,.113,O),R(Vector3(0,1.8,-.005),.098,.117,O)],10)
	for i in 7: var a:=TAU*i/7; asta(Vector3(sin(a)*.09,1.795,cos(a)*.108),Vector3(sin(a)*.1,1.885,cos(a)*.12),.022,O,H,.002,4)
	var p:=w({lowerarm_l=1}); for q in [[.2,.02,0x8f2f1f],[.15,.03,0xc98a34],[.09,.04,0xe6d9ba],[.04,.055,0x2c2a30]]: g.tubo([[Vector3(.6,1.44+q[1]*.0,-.07+.05),Vector3(0,q[0],0),Vector3(q[0],0,0),C(q[2]),p],[Vector3(.6,1.44,-.07+.055+q[1]),Vector3(0,q[0]*.95,0),Vector3(q[0]*.95,0,0),C(q[2]),p]].map(func(e): return [e[0],e[2],e[1],e[3],e[4]]),12)
func v_elefante():
	var M:Color=c.pel; var S:=C(0x6d6a66); gonna(C(0x8f2f1f),C(0xc98a34),1.02,.62,Vector2(.166,.14),Vector2(.2,.19),{n=14,f=4}); tessere(90,1.44,1.0,.2,.16,[0x6d6a66,0xa7a39a,0xc98a34,0x8d8a84])
	g.tubo([R(Vector3(0,1.52,-.02),.13,.14,M,w({neck_01=.6,Head=.4})),R(Vector3(0,1.62,.01),.19,.2,M),R(Vector3(0,1.76,.01),.21,.22,M),R(Vector3(0,1.89,-.01),.16,.18,M),R(Vector3(0,1.95,-.02),.07,.08,M)],12,true,true,.03)
	var pr:=[[0,1.70,.17,.095],[0,1.62,.28,.085],[0,1.50,.35,.072],[0,1.36,.37,.06],[.01,1.23,.35,.05],[.02,1.13,.37,.043],[.03,1.08,.43,.035]]; var L:=[]
	for i in pr.size(): var q=pr[i]; var q2=pr[mini(i+1,6)]; var q1=pr[maxi(i-1,0)]; var d:=(Vector3(q2[0],q2[1],q2[2])-Vector3(q1[0],q1[1],q1[2])).normalized(); L.append([Vector3(q[0],q[1],q[2]),d.cross(Vector3.RIGHT).normalized()*q[3],-Vector3.RIGHT*q[3],M if i%2 else S,H])
	g.tubo(L,8)
	for s in [-1,1]:
		var E:=[]; for i in 9: var a:=lerpf(-1.9,1.9,i/8.0); E.append(Vector3(s*(.2+cos(a)*.27+.05),1.72+sin(a)*.26-.04,-.04-.07*cos(a)))
		var ce:=Vector3(s*.17,1.74,0)
		for i in 8: g.tri(ce,E[i],E[i+1],S,[H,H,H]); g.tri(ce,E[i+1],E[i],S.lightened(.1),[H,H,H])
		g.tubo([[Vector3(s*.1,1.6,.2),Vector3(.03,0,0),Vector3(0,.03,0),C(0xfff3d6),H],[Vector3(s*.15,1.52,.36),Vector3(.024,0,0),Vector3(0,.024,0),C(0xfff3d6),H],[Vector3(s*.15,1.56,.52),Vector3(.004,0,0),Vector3(0,.004,0),C(0xfff3d6),H]],6); g.scatola(T(s*.115,1.79,.195),Vector3(.035,.022,.02),Color(0,0,0,0),H)
	g.scatola(T(0,1.9,.13,-.6),Vector3(.16,.1,.02),C(0xc98a34),H,.4)
func coda(k:Color,k2:Color,pin:Color,s:=1.0):
	gonna(k,k2,1.05,.1,Vector2(.15,.12),Vector2(.27,.25)*s,{n=16,f=10,righe=k2,curva=1.6,pieghe=.03})
	for i in 11: var a:=TAU*i/11+.2; var d:=Vector3(sin(a),0,cos(a)); var p:=w({calf_l=.5 if d.x>0 else .15,calf_r=.5 if d.x<=0 else .15,pelvis=.2}); var la:=Vector3(cos(a),0,-sin(a)); var o:=Vector3(0,.13,-.025)+d*.25*s*K; g.tri(o-la*.06,o+d*.22+Vector3(0,-.09,0),o+la*.06,pin,[p,p,p]); g.tri(o-la*.06,o+la*.06,o+d*.22+Vector3(0,-.09,0),pin,[p,p,p])
func pinne(k:Color):
	for s in [-1,1]:
		var L:="l" if s>0 else "r"
		for q in [[w({("clavicle_"+L):.6,"spine_03":.4}),Vector3(s*.13,1.46,-.13),Vector3(s*.2,.24,-.2)],[w({("lowerarm_"+L):1}),Vector3(s*.6,1.44,-.1),Vector3(s*.02,.06,-.2)]]:
			for i in 3: var a:Vector3=q[1]+Vector3(s*.035*i,-.01*i,0); var b:Vector3=a+q[2]*(1-i*.22)+Vector3(s*.04*i,-.05*i,0); var m:=(a+b)/2+Vector3(s*.05,.0,.02); g.tri(a,b,m,k,[q[0],q[0],q[0]]); g.tri(a,m,b,k,[q[0],q[0],q[0]])
func v_sirena():
	coda(c.cal,c.fas,C(0x86b3ac)); capelli(C(0x26423f),1.12,.09); alghe(8,0x3f6b58); pinne(C(0x7fb0a8)); var M:=C(0x7d8283)
	for i in 14: var a:=TAU*i/14; toro(T(sin(a)*.155*K,1.03,cos(a)*.13*K-.02,PI/2*(i%2),a,0),.026,.007,6,M,w({pelvis=.6,spine_01=.4}))
	for s in [-1,1]: var L:="l" if s>0 else "r"; toro(T(s*.67,1.44,-.07,0,PI/2),.045,.011,8,M,w({("lowerarm_"+L):1}))
func v_cristalda():
	coda(C(0x4f938d),C(0x3f7a78),C(0xa8d0c6)); capelli(C(0x2f1c18),1.02,.09)
	for s in [-1,1]: var L:="l" if s>0 else "r"; toro(T(s*.67,1.44,-.07,0,PI/2),.036,.006,8,C(0x9a4a40),w({("lowerarm_"+L):1}))
	for i in 7: g.sasso(T((i-3)*.03,1.475-.012*(3-absi(i-3)),.075-.004*absi(i-3)).scaled_local(Vector3.ONE*.011),C(0xf6efe4),0,0,i,w({spine_03=1}))
func corona(k:Color,n:int,h:float): 
	g.tubo([R(Vector3(0,1.775,-.008),.09,.108,k),R(Vector3(0,1.81,-.01),.094,.112,k)],12)
	for i in n: var a:=TAU*i/n; asta(Vector3(sin(a)*.09,1.8,cos(a)*.108-.01),Vector3(sin(a)*.1,1.8+h*(1.0 if i%2 else .65),cos(a)*.12-.01),.015,k,H,.002,4)
func v_dama():
	var O:=C(0xe0a83a); var M:=C(0x7a1a28); gonna(c.cam,O,1.06,.05,Vector2(.142,.118),Vector2(.34,.33),{n=18,f=10,pieghe=.05,curva=1.25}); capelli(C(0xa83e1c),1.02,.1); corona(O,10,.1)
	mantellina(M,C(0x5a1220),.16); velo(C(0xe9e2d2)); toro(T(0,1.46,-.015,PI/2),.085,.012,12,O,w({spine_03=1})); g.sasso(T(0,1.43,.09).scaled_local(Vector3.ONE*.026),C(0xb3261e),0,0,1,w({spine_03=1}))
func mantellina(k:Color,k2:Color,fine:float): # manto rigido alle spalle, fino a terra
	var n:=9; var P:=[]
	for j in 9:
		var u:=j/8.0; var y:=lerpf(1.47,fine,u); var q:=[]
		for i in n: var a:=lerpf(-1.25,1.25,i/(n-1.0)); var r:=lerpf(.19,.38,u)*K; q.append(Vector3(sin(a)*r*(1.08 if i%2 else 1.0),y,-.03-cos(a)*r*(.72+.35*u)))
		P.append(q)
	var ww:=func(p:Vector3): var l:=smoothstep(-.15,.15,p.x); var a:=smoothstep(1.05,1.4,p.y); var b:=smoothstep(.9,.3,p.y)*.55; return w({spine_03=a+.001,pelvis=(1-a)*(1-b)+.001,calf_l=(1-a)*b*l+.001,calf_r=(1-a)*b*(1-l)+.001})
	for j in 8:
		for i in n-1:
			for z in [[P[j][i],P[j][i+1],P[j+1][i]],[P[j][i+1],P[j+1][i+1],P[j+1][i]]]: var W:=[ww.call(z[0]),ww.call(z[1]),ww.call(z[2])]; var e:Color=k if (i+j)%3 else k2; g.tri(z[0],z[1],z[2],e,W); g.tri(z[0],z[2],z[1],k2,[W[0],W[2],W[1]])
func velo(k:Color):
	var n:=8; var P:=[]
	for j in 5:
		var u:=j/4.0; var q:=[]
		for i in n: var a:=lerpf(-1.7,1.7,i/(n-1.0)); q.append(Vector3(sin(a)*(.1+.05*u),lerpf(1.79,1.38,u),-.02-cos(a)*(.11+.06*u)))
		P.append(q)
	for j in 4:
		for i in n-1:
			for z in [[P[j][i],P[j][i+1],P[j+1][i]],[P[j][i+1],P[j+1][i+1],P[j+1][i]]]:
				var W:=[]; for p in z: var s:=smoothstep(1.6,1.4,p.y); W.append(w({Head=1-s+.001,spine_03=s+.001}))
				g.tri(z[0],z[1],z[2],k,W); g.tri(z[0],z[2],z[1],k,[W[0],W[2],W[1]])
func v_cavaliere():
	var O:=C(0xc99a45); var S:Color=c.gil; var D:Color=c.cal; var p:=w({spine_03=1}); gonna(D,O,1.05,.62,Vector2(.163,.13),Vector2(.225,.2),{n=16,f=5,pieghe=.05}); g.scatola(T(0,.8,.2,-.12),Vector3(.2,.52,.02),C(0x8a2f22),w({pelvis=.5,thigh_l=.25,thigh_r=.25}),.8)
	g.tubo([R(Vector3(0,1.53,.01),.085,.095,D,w({neck_01=.5,Head=.5})),R(Vector3(0,1.6,.01),.112,.128,S),R(Vector3(0,1.76,.008),.112,.128,S),R(Vector3(0,1.84,.0),.09,.1,S),R(Vector3(0,1.95,-.01),.012,.012,O)],8,true,true,0,.2)
	g.scatola(T(0,1.69,.128),Vector3(.17,.024,.03),C(0x0b0709),H); g.scatola(T(0,1.62,.13),Vector3(.02,.15,.03),C(0x0b0709),H)
	for s in [-1,1]:
		g.scatola(T(s*.036,1.69,.14),Vector3(.034,.013,.012),Color(0,0,0,0),H); var L:="l" if s>0 else "r"; var q:=w({("upperarm_"+L):.6,("clavicle_"+L):.4})
		for i in 3: g.sasso(T(s*(.2+i*.045),1.52-i*.035,-.065).scaled_local(Vector3(.13,.075,.13)*(1-i*.12)),[D,S,D][i],1,.08,i,q)
		asta(Vector3(s*.24,1.56,-.065),Vector3(s*.33,1.76,-.08),.03,O,q,.002)
	var ce:=Vector3(0,1.5,-.27); toro(T(0,1.5,-.27),.42,.036,24,S,p); toro(T(0,1.5,-.27),.25,.022,20,O,p); toro(T(0,1.5,-.27),.09,.026,12,S,p) # il rosone sulla schiena
	for i in 16: var a:=TAU*i/16; var d:=Vector3(sin(a),cos(a),0); asta(ce+d*.09,ce+d*.42,.014,S,p,.014,4); if i%2: g.sasso(T(ce.x+d.x*.335,ce.y+d.y*.335,ce.z).scaled_local(Vector3(.045,.045,.02)),C(0x7b4a68),0,0,i,p)
	asta(Vector3(0,1.42,-.12),ce+Vector3(0,-.08,0),.04,D,p)
	g.scatola(T(.09,1.3,.125*K,0,0,.55),Vector3(.012,.34,.02),C(0x3a2420),w({spine_03=.6,spine_01=.4})); g.scatola(T(-.1,1.25,.12*K,0,0,-.45),Vector3(.01,.24,.02),C(0x3a2420),w({spine_03=.5,spine_01=.5}))
func v_tarantata():
	var Ro:=C(0xb3261e); gonna(c.cam,Ro,1.05,.13,Vector2(.142,.118),Vector2(.36,.34),{n=18,f=9,pieghe=.07,curva=1.2,frangia=.02}); capelli(C(0x120c12),1.0,.105)
	asta(Vector3(.12,1.04,.09),Vector3(.2,.55,.24),.028,Ro,w({pelvis=.4,thigh_l=.6}),.02,4); asta(Vector3(.09,1.04,.1),Vector3(.09,.62,.25),.024,Ro,w({pelvis=.4,thigh_l=.6}),.016,4)
	g.tubo([Y(1.47,.13,.1,-.035,Ro,{spine_03=1}),Y(1.42,.19,.125,-.03,Ro,{spine_03=1}),Y(1.36,.2,.135,-.025,C(0x8f1c16),{spine_03=1})],12)
	for s in [-1,1]: g.tubo([R(Vector3(s*.05,1.79,.09),.028,.012,C(0x120c12)),R(Vector3(s*.062,1.68,.112),.022,.012,C(0x120c12)),R(Vector3(s*.055,1.55,.105),.006,.006,C(0x120c12))],4)
func v_leucasia():
	coda(c.gil,c.fas,C(0xbfe0da),1.25); capelli(C(0xf4f7f2),.86,.12); pinne(C(0xbfe0da)); var co:=C(0xe7826a)
	for i in 9: var a:=(i-4)*.36; asta(Vector3(sin(a)*.085,1.8,cos(a)*.1-.01),Vector3(sin(a)*.15,1.9+.09*(1-absf(a)/1.5),cos(a)*.11-.02),.016,co,H,.003,4); if i%2: asta(Vector3(sin(a)*.12,1.86,cos(a)*.105-.015),Vector3(sin(a)*.2,1.92,cos(a)*.11),.009,co,H,.002,4)
	for i in 9: g.sasso(T((i-4)*.036,1.475-.014*(4-absi(i-4)),.08-.005*absi(i-4)).scaled_local(Vector3.ONE*.018),C([0xf3d9cc,0xe7b9a6][i%2]),0,.1,i,w({spine_03=1}))
	for s in [-1,1]: g.sasso(T(s*.065,1.33,.1).scaled_local(Vector3(.062,.058,.03)),C(0xf3d9cc),1,.06,3,w({spine_03=1}))
	g.tubo([Y(1.07,.137,.112,-.014,C(0xc08a3a),{spine_01=1}),Y(1.03,.147,.118,-.02,C(0xc08a3a),{pelvis=.5,spine_01=.5})],12)
func v_mena():
	gonna(c.cal,C(0x35303c),1.05,.1,Vector2(.145,.12),Vector2(.27,.26),{n=16,f=8,pieghe=.05}); gonna(C(0x6f6a78),C(0x5a5562),1.04,.45,Vector2(.15,.125),Vector2(.2,.23),{n=14,f=4}); capelli(C(0xe8dccb),1.66,.08,false)
	var S:=C(0x3a3440); g.tubo([Y(1.36,.215,.16,-.03,S,{spine_03=1}),Y(1.46,.19,.14,-.035,S,{spine_03=1}),R(Vector3(0,1.53,-.02),.1,.105,S,w({neck_01=1})),R(Vector3(0,1.62,-.035),.105,.1,S),R(Vector3(0,1.74,-.035),.108,.115,S),R(Vector3(0,1.82,-.04),.08,.095,S),R(Vector3(0,1.855,-.045),.03,.04,S)],12)
	g.scatola(T(0,1.675,.08),Vector3(.115,.17,.05),c.pel,H,.8); for s in [-1,1]: g.scatola(T(s*.03,1.69,.107),Vector3(.026,.01,.008),C(0x140d0c),H)
	g.scatola(T(0,1.668,.125,-.3),Vector3(.024,.055,.03),c.pel,H,.55); g.scatola(T(0,1.618,.106),Vector3(.04,.007,.006),C(0x7a3a30),H)
func v_scalzo(): # folletto e bambino piccolissimo, mai battezzato: camicina, guance tonde, due ciuffi; lo zucchetto e' di v_folletto
	gonna(C(0xeee6d4),C(0xd8ccb4),1.08,.52,Vector2(.15,.14),Vector2(.215,.205),{n=14,f=5,pieghe=.04})
	var N:=C(0x3a2a20); g.tubo([R(Vector3(0,1.75,-.02),.085,.1,N),R(Vector3(0,1.8,-.018),.07,.086,N),R(Vector3(0,1.832,-.018),.03,.04,N)],10); g.scatola(T(.012,1.8,.07,.5,0,.3),Vector3(.05,.05,.02),N,H,.4)
	for s in [-1,1]: g.sasso(T(s*.046,1.638,.072).scaled_local(Vector3(.032,.028,.028)),(c.pel as Color).lerp(C(0xd8604a),.35),1,.04,1,H); g.cono(T(s*.074,1.685,-.005,0,0,-s*1.05),.026,.003,.085,c.pel,5,H) # orecchie da folletto
func v_scazzamurill(): v_folletto()
func v_folletto():
	v_scalzo(); var Z:=C(0xc4201a); g.tubo([R(Vector3(0,1.745,-.004),.1,.118,Z.darkened(.25)),R(Vector3(0,1.775,-.004),.102,.12,Z.darkened(.25)),R(Vector3(0,1.78,-.006),.096,.113,Z),R(Vector3(.008,1.87,-.025),.074,.085,Z),R(Vector3(.03,1.94,-.07),.045,.05,Z),R(Vector3(.055,1.95,-.13),.026,.03,Z),R(Vector3(.07,1.9,-.175),.012,.014,Z)],10); g.sasso(T(.074,1.875,-.185).scaled_local(Vector3.ONE*.024),C(0xf0e2c4),0,0,2,H)
func v_uriano(): # annegato di guardia: elmo apulo di bronzo calato sugli occhi, tunica a triangoli dauni, alghe
	var O:=C(0x8a7a44); var V:=C(0x5f8a6a); gonna(c.cam,C(0x6a2f26),1.04,.62,Vector2(.16,.13),Vector2(.23,.2),{n=14,f=5,pieghe=.06,frangia=.04,righe=C(0xb09a72)})
	g.tubo([R(Vector3(0,1.66,-.02),.1,.12,O),R(Vector3(0,1.74,-.01),.108,.128,V),R(Vector3(0,1.84,-.014),.09,.11,O),R(Vector3(0,1.9,-.018),.035,.045,V)],11); g.scatola(T(0,1.69,.118),Vector3(.022,.11,.02),O,H,.7); for s in [-1,1]: g.scatola(T(s*.07,1.63,.085,0,-s*.35),Vector3(.02,.13,.09),O,H,.8)
	for i in 9: var u:=i/8.0; var a:=lerpf(.6,-1.4,u); g.sasso(T(0,1.79+cos(a)*.15,sin(a)*.15-.02,a).scaled_local(Vector3(.016,.06,.03)),C(0x3f6a48),0,.15,i,H)
	g.tubo([Y(1.12,.165,.13,-.01,O,{spine_02=1}),Y(1.3,.195,.155,-.012,V,{spine_02=.4,spine_03=.6}),Y(1.42,.18,.14,-.025,O,{spine_03=1})],11) # il pettorale a tre dischi
	for q in [[-.07,1.36],[.07,1.36],[0,1.24]]: g.sasso(T(q[0],q[1],.15).scaled_local(Vector3(.062,.062,.022)),C(0xa8924c),1,0,0,w({spine_02=.5,spine_03=.5}))
	alghe(7)
func v_stele(): # una lastra daunia che si e' alzata: il corpo e' la pietra scolpita, la testa un ciottolo
	var k:=C(0xb2aa90); var n:=C(0x6f4a3c); var p:=w({spine_02=.7,spine_01=.3}); g.scatola(T(0,1.0,-.01),Vector3(.72,1.26,.44),k,p,.97); g.scatola(T(0,1.64,-.01),Vector3(.84,.1,.48),k,p); g.sasso(T(0,1.86,.0).scaled_local(Vector3(.16,.21,.17)),k,1,.03,0,H); for s in [-1,1]: g.sasso(T(s*.055,1.88,.155).scaled_local(Vector3(.016,.012,.014)),Color(0,0,0,0),0,0,0,H)
	g.scatola(T(0,1.82,.165),Vector3(.024,.09,.03),k,H)
	for s in [-1,1]:
		for y in [.7,.94,1.3,1.54]: g.scatola(T(0,y,-.01+s*.222),Vector3(.62,.022,.012),n,p)
		for i in 6: g.scatola(T(-.25+i*.1,.82,-.01+s*.222,0,0,.5 if i%2 else -.5),Vector3(.025,.2,.01),n,p); g.scatola(T(-.25+i*.1,1.42,-.01+s*.222,0,0,-.5 if i%2 else .5),Vector3(.02,.18,.01),n,p)
		for e in [-1,1]: g.scatola(T(e*.14,1.12,-.01+s*.224,0,0,e*.45),Vector3(.34,.045,.012),n,p)
	g.sasso(T(0,1.2,.215).scaled_local(Vector3(.07,.07,.02)),n,1,0,0,p)
func v_prelato(): # mitra, piviale, e le canne che gli crescono addosso
	var P2:=C(0x6a2a4a); var O:=C(0xc9a84a); var M:=C(0xd9d0b0); gonna(C(0x8f8a6a),O,1.05,.06,Vector2(.17,.14),Vector2(.3,.28),{n=18,f=8,pieghe=.07}); barba(C(0x8a9a84),1.7)
	g.tubo([Y(1.52,.13,.125,-.03,O,{spine_03=.7,neck_01=.3}),Y(1.43,.25,.18,-.035,P2,{spine_03=1}),Y(1.2,.3,.22,-.035,P2,{spine_03=.5,spine_02=.5}),Y(.9,.33,.25,-.03,P2,{spine_01=1}),Y(.84,.335,.255,-.03,O,{pelvis=1})],14)
	for s in [-1,1]: g.tubo([[Vector3(0,1.76,-.004),Vector3(.1,0,0),Vector3(0,0,.05),M,H],[Vector3(0,1.9,s*.05),Vector3(.115,0,0),Vector3(0,0,.03),M,H],[Vector3(0,2.1,s*.05),Vector3(.02,0,0),Vector3(0,0,.01),O,H]],8)
	g.tubo([R(Vector3(0,1.75,-.004),.108,.125,O),R(Vector3(0,1.785,-.004),.108,.125,O)],11); g.scatola(T(0,1.92,.085),Vector3(.022,.24,.012),O,H)
	for i in 13: var a:=-2.6+i*.43; var x:=sin(a)*.24; var l:=.5+.12*(i%4); asta(Vector3(x,1.38,-.14-.05*(i%2)),Vector3(x*1.6,1.45+l,-.26-.05*(i%3)),.01,C(0x8a8a4e),w({spine_03=1}),.004,3); if i%3==0: g.sasso(T(x*1.6,1.45+l,-.26-.05*(i%3)).scaled_local(Vector3(.022,.08,.022)),C(0x5a4030),0,0,i,w({spine_03=1}))
	alghe(6)
func v_tauro(): # testa di toro su un corpo di re: il bronzo mangiato dall'acqua, il manto d'alga, la corona sulle corna
	var O:=C(0xb08a3a); var V:=C(0x5f8f72); var N:=C(0x3a2f2c); var P2:=C(0x54443c); var X:=C(0x2f5a4a); var sp:=w({spine_03=1}); var ne:=w({neck_01=.6,spine_03=.4}); gonna(C(0x5a2430),O,1.04,.5,Vector2(.19,.16),Vector2(.28,.25),{n=16,f=6,pieghe=.08,righe=C(0x6a2f3a)})
	g.tubo([Y(1.0,.18,.15,-.02,O,{pelvis=1}),Y(1.12,.175,.15,-.015,V,{spine_01=1}),Y(1.3,.22,.185,-.01,O,{spine_02=1}),Y(1.44,.22,.17,-.03,V,{spine_03=1}),Y(1.52,.15,.14,-.04,O,{spine_03=1})],13)
	g.tubo([R(Vector3(0,1.48,-.06),.2,.19,N,sp),R(Vector3(0,1.62,-.03),.18,.19,N,ne),R(Vector3(0,1.74,.0),.145,.16,P2,H)],11,true,true,.05) # il collo
	g.tubo([[Vector3(0,1.84,-.1),Vector3(.11,0,0),Vector3(0,.1,0),N,H],[Vector3(0,1.85,.04),Vector3(.145,0,0),Vector3(0,.125,0),P2,H],[Vector3(0,1.8,.18),Vector3(.11,0,0),Vector3(0,.1,0),P2,H],[Vector3(0,1.72,.31),Vector3(.078,0,0),Vector3(0,.068,0),P2,H],[Vector3(0,1.69,.38),Vector3(.072,0,0),Vector3(0,.056,0),C(0x8a7468),H]],11)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; var br:=w({("upperarm_"+L):1}); g.sasso(T(s*.115,1.87,.13).scaled_local(Vector3(.022,.024,.03)),Color(0,0,0,0),1,0,0,H); g.sasso(T(s*.035,1.7,.44).scaled_local(Vector3(.016,.014,.012)),N,0,0,0,H)
		g.tubo([[Vector3(s*.12,1.93,.0),Vector3(0,.045,0),Vector3(0,0,.045),C(0xd9ceb0),H],[Vector3(s*.3,1.96,.02),Vector3(0,.04,0),Vector3(0,0,.04),C(0xd9ceb0),H],[Vector3(s*.43,2.08,.08),Vector3(0,.026,0),Vector3(0,0,.026),C(0xb8a888),H],[Vector3(s*.42,2.27,.16),Vector3(0,.003,0),Vector3(0,0,.003),C(0x4a3a30),H]],7); g.tubo([[Vector3(s*.2,1.915,.01),Vector3(0,.052,0),Vector3(0,0,.052),O,H],[Vector3(s*.25,1.925,.015),Vector3(0,.05,0),Vector3(0,0,.05),O,H]],8)
		g.tubo([[Vector3(s*.13,1.86,-.05),Vector3(0,.035,0),Vector3(0,0,.03),N,H],[Vector3(s*.27,1.81,-.07),Vector3(0,.045,0),Vector3(0,0,.015),N,H],[Vector3(s*.34,1.77,-.07),Vector3(0,.006,0),Vector3(0,0,.004),N,H]],5) # orecchie
		g.sasso(T(s*.27,1.5,-.05).scaled_local(Vector3(.14,.1,.14)),O,1,.03,0,br); for i in 3: g.cono(T(s*(.24+.05*i),1.57,-.05,0,0,-s*(.2+.25*i)),.022,0,.1,V,5,br)
		g.tubo([[Vector3(s*.17,1.5,-.15),Vector3(.09,0,0),Vector3(0,0,.016),X,sp],[Vector3(s*.21,1.05,-.25),Vector3(.15,0,0),Vector3(0,0,.016),X,w({spine_02=1})],[Vector3(s*.19,.4,-.34),Vector3(.18,0,0),Vector3(0,0,.014),C(0x1f3f38),w({pelvis=1})],[Vector3(s*.15,.14,-.4),Vector3(.05,0,0),Vector3(0,0,.01),C(0x1f3f38),w({pelvis=1})]],5)
	for i in 7: g.cono(T((i-3)*.05,1.95-.008*absi(i-3),.02+.01*absi(i-3)),.016,0,.11+.03*(i%2),O,5,H)
	toro(T(0,1.655,.42,.3),.04,.008,10,O,H); alghe(9)
func v_nunzia(): # il fazzoletto, il grembiule, il filo rosso in mano
	gonna(c.cal,C(0x443848),1.05,.1,Vector2(.145,.12),Vector2(.31,.34),{n=16,f=8,pieghe=.06}); fazzoletto(0xe8e0cc); capelli(C(0x3a241a),1.5,.09); g.tubo([[Vector3(0,1.02,.12),Vector3(.13,0,0),Vector3(0,0,.012),C(0xe8e0cc),w({pelvis=1})],[Vector3(0,.55,.22),Vector3(.15,0,0),Vector3(0,0,.012),C(0xdcd2ba),w({pelvis=1})]],5)
	var m:=w({hand_l=1}); var o:=Vector3(.86,1.42,-.05); g.sasso(T(o.x,o.y,o.z).scaled_local(Vector3(.075,.075,.075)),C(0xe0603a),2,.06,1,m); for i in 3: toro(T(o.x,o.y,o.z,i*1.1,i*.9),.074,.006,10,C(0xb8442a),m)
func v_pescecane(): # la testa e' tutta bocca; pinna sulla schiena, la coda che struscia, le braccia fatte a pinne
	var V:=C(0x5f7684); var S2:=C(0x3c4e5a); var P2:=C(0xd6d8cc); var R2:=C(0x7a1f24); var D2:=C(0xf4eeda); var sp:=w({spine_03=1}); var pe:=w({pelvis=1})
	g.tubo([Y(1.0,.25,.2,0,S2,{pelvis=1}),Y(1.18,.31,.27,.03,V,{spine_02=1}),Y(1.4,.32,.28,.02,V,{spine_03=1}),R(Vector3(0,1.58,.0),.27,.25,V,w({spine_03=.5,neck_01=.5})),R(Vector3(0,1.72,.02),.22,.22,V,w({neck_01=.4,Head=.6}))],13,true,true,.03)
	g.tubo([[Vector3(0,1.12,.16),Vector3(.2,0,0),Vector3(0,.14,.05),P2,w({spine_02=1})],[Vector3(0,1.36,.2),Vector3(.21,0,0),Vector3(0,.14,.07),P2,sp]],9)
	g.tubo([[Vector3(0,1.74,-.14),Vector3(.15,0,0),Vector3(0,.13,0),V,H],[Vector3(0,1.8,.06),Vector3(.23,0,0),Vector3(0,.15,0),V,H],[Vector3(0,1.84,.3),Vector3(.2,0,0),Vector3(0,.11,0),V,H],[Vector3(0,1.87,.52),Vector3(.12,0,0),Vector3(0,.065,0),V,H],[Vector3(0,1.88,.68),Vector3(.02,0,0),Vector3(0,.015,0),S2,H]],11) # il muso
	g.tubo([[Vector3(0,1.6,.04),Vector3(.19,0,0),Vector3(0,.05,0),P2,H],[Vector3(0,1.53,.24),Vector3(.17,0,0),Vector3(0,.04,0),P2,H],[Vector3(0,1.5,.44),Vector3(.09,0,0),Vector3(0,.025,0),P2,H]],9) # la mascella
	g.sasso(T(0,1.67,.2).scaled_local(Vector3(.17,.075,.2)),R2,1,0,1,H)
	for i in 11: var a:=-1.25+i*.25; var q:=Vector3(sin(a)*.17,1.745+.02*cos(a),.12+cos(a)*.36); g.cono(T(q.x,q.y,q.z,PI),.021,.0,.075,D2,4,H); if i%2==0: g.cono(T(q.x*.88,1.555,q.z*.9),.019,.0,.065,D2,4,H)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; g.sasso(T(s*.205,1.86,.2).scaled_local(Vector3(.022,.034,.034)),Color(0,0,0,0),1,0,0,H); for i in 3: g.scatola(T(s*.27,1.56-.05*i,-.03-.03*i,.25),Vector3(.012,.1,.014),S2,w({spine_03=.6,neck_01=.4}))
		g.tubo([[Vector3(s*.3,1.45,-.03),Vector3(0,.07,0),Vector3(0,0,.09),V,w({("upperarm_"+L):1})],[Vector3(s*.5,1.3,-.14),Vector3(0,.03,0),Vector3(0,.02,.13),S2,w({("upperarm_"+L):.5,("lowerarm_"+L):.5})],[Vector3(s*.62,1.08,-.3),Vector3(0,.008,0),Vector3(0,.01,.03),S2,w({("lowerarm_"+L):1})]],6)
	g.tubo([[Vector3(0,1.42,-.2),Vector3(.045,0,0),Vector3(0,.17,.06),V,sp],[Vector3(0,1.62,-.38),Vector3(.025,0,0),Vector3(0,.1,.05),S2,sp],[Vector3(0,1.78,-.54),Vector3(.006,0,0),Vector3(0,.012,.01),S2,sp]],6)
	g.tubo([[Vector3(0,.95,-.12),Vector3(.2,0,0),Vector3(0,.17,.04),V,pe],[Vector3(0,.66,-.42),Vector3(.13,0,0),Vector3(0,.11,.04),V,pe],[Vector3(0,.44,-.76),Vector3(.07,0,0),Vector3(0,.07,.02),S2,pe]],9); for s in [-1,1]: g.tubo([[Vector3(0,.44,-.76),Vector3(.02,0,0),Vector3(0,.07,0),S2,pe],[Vector3(0,.44+s*.18+.06,-.98),Vector3(.014,0,0),Vector3(0,.05,.04),V,pe],[Vector3(0,.44+s*.34+.1,-1.14),Vector3(.003,0,0),Vector3(0,.008,0),S2,pe]],5)
	alghe(5); rete(6,0x8a8468,1.1)
func v_rosetta(): # bagnata di mare, con due fagotti in braccio
	gonna(c.cal,C(0x4f3644),1.05,.08,Vector2(.145,.12),Vector2(.29,.27),{n=16,f=8,pieghe=.06}); capelli(C(0x5a2f1c),1.1,.1); var F:=C(0x5aa6d8); g.sasso(T(.07,1.83,.02).scaled_local(Vector3(.045,.03,.02)),F,1,0,1,H); g.sasso(T(.13,1.82,.01).scaled_local(Vector3(.035,.028,.018)),F,1,0,2,H)
	for s in [-1,1]: # i gemelli, fasciati, contro il petto
		g.tubo([[Vector3(s*.03,1.1,.2),Vector3(.045,0,0),Vector3(0,0,.045),C(0xece4d2),w({spine_02=1})],[Vector3(s*.08,1.22,.21),Vector3(.066,0,0),Vector3(0,0,.064),C(0xf4eee0),w({spine_02=.5,spine_03=.5})],[Vector3(s*.115,1.34,.2),Vector3(.056,0,0),Vector3(0,0,.054),C(0xece4d2),w({spine_03=1})]],8); g.sasso(T(s*.125,1.4,.21).scaled_local(Vector3(.05,.052,.05)),c.pel.lightened(.08),1,0,1,w({spine_03=1})); g.sasso(T(s*.128,1.425,.195).scaled_local(Vector3(.052,.042,.05)),C(0xf4eee0),1,0,2,w({spine_03=1})); for i in 2: g.tubo([[Vector3(s*(.045+.03*i)-.066,1.14+.08*i,.215),Vector3(0,.012,0),Vector3(0,0,.05),F,w({spine_02=1})],[Vector3(s*(.045+.03*i)+.066,1.17+.08*i,.215),Vector3(0,.012,0),Vector3(0,0,.05),F,w({spine_02=1})]],5)
func v_fiordaliso(): # di nuovo ragazzo; i fiocchi se li e' tenuti
	capelli(C(0xd8c49c),1.62,.08); var F:=C(0x5aa6d8); for s in [-1,1]: g.sasso(T(s*.035,1.47,.13,0,0,s*.3).scaled_local(Vector3(.045,.026,.016)),F,1,0,1,w({spine_03=1})); g.sasso(T(s*.05,1.84,.0).scaled_local(Vector3(.03,.03,.03)),C(0xe8d6b0),0,.2,1,H)
func v_baborca(tuppo:=false): # vecchia e grossa, color d'acqua di pozzo. I capelli sono un nido finche' qualcuno non la pettina
	gonna(c.cal,C(0x3c4a46),1.07,.06,Vector2(.17,.15),Vector2(.34,.32),{n=18,f=9,pieghe=.07}); gonna(C(0x9fa896),C(0x848e7e),1.05,.42,Vector2(.175,.155),Vector2(.24,.27),{n=14,f=4}); fazzoletto(0x7a4a3a)
	var b:=C(0xc9cfc0)
	if tuppo:
		capelli(b,1.66,.08,false); g.sasso(T(0,1.84,-.075).scaled_local(Vector3(.06,.055,.055)),b,1,.1,2,H); g.sasso(T(0,1.805,-.06).scaled_local(Vector3(.045,.02,.045)),C(0xa3221c),0,0,1,H); trave_(Vector3(-.09,1.86,-.08),Vector3(.09,1.835,-.07),.005,C(0xd9a53a))
	else:
		capelli(b,1.15,.12)
		for i in 26: var a:=i*2.4; var u:=(i+.5)/26; g.sasso(T(sin(a)*.115*sqrt(1-u*u*.8),1.72+u*.15,cos(a)*.1*sqrt(1-u*u*.8)-.045,i,a).scaled_local(Vector3(.045,.03,.04)),b.darkened(.07*(i%4)),0,.45,i,H)
		alghe(7)
func trave_(a:Vector3,b:Vector3,r:float,k:Color): g.tubo([[a,Vector3(0,r,0),Vector3(0,0,r),k,H],[b,Vector3(0,r,0),Vector3(0,0,r),k,H]],5)
func v_baborcat(): v_baborca(true)
func v_masciara():
	gonna(c.cal,C(0x2c2436),1.05,.08,Vector2(.145,.12),Vector2(.3,.28),{n=16,f=9,pieghe=.07}); capelli(C(0x15111a),1.05,.1); mantellina(C(0x2a2032),C(0x3a2440),.75)
	for i in 5: g.sasso(T((i-2)*.036,1.465-.012*(2-absi(i-2)),.08-.005*absi(i-2)).scaled_local(Vector3(.012,.018,.01)),C(0xd8cbb0),0,0,i,w({spine_03=1}))
# chi scese alla grotta e risale all'indietro: mantello corto, cappello largo, conchiglia, bisaccia
func v_pellegrino():
	gonna(c.gil,C(0x463828),1.04,.42,Vector2(.165,.13),Vector2(.24,.21),{n=14,f=6,pieghe=.05,frangia=.05}); var M:=C(0x4a3d30)
	g.tubo([Y(1.5,.11,.115,-.03,M,{spine_03=.7,neck_01=.3}),Y(1.42,.215,.155,-.035,M,{spine_03=1}),Y(1.26,.25,.185,-.03,M,{spine_03=.6,spine_02=.4}),Y(1.2,.245,.18,-.03,M,{spine_02=1})],12)
	var F:=C(0x5a4632); g.tubo([R(Vector3(0,1.74,0),.1,.118,F),R(Vector3(0,1.73,-.005),.235,.235,F),R(Vector3(0,1.75,-.005),.232,.232,F),R(Vector3(0,1.77,-.004),.104,.12,C(0x8a2f22)),R(Vector3(0,1.85,-.01),.085,.1,F),R(Vector3(0,1.88,-.01),.03,.04,F)],13,true,true,.03)
	g.sasso(T(0,1.8,.115).scaled_local(Vector3(.035,.035,.014)),C(0xf0e4cc),0,0,0,H); barba(C(0x6a6058),1.7)
	g.scatola(T(-.2,1.0,.02),Vector3(.09,.2,.17),C(0x7a5a38),w({pelvis=1})); asta(Vector3(-.2,1.1,.02),Vector3(.12,1.47,.03),.014,C(0x7a5a38),w({spine_02=1}),-1,4)
func v_longobardo(): # elmo a lamelle, barba divisa, maglia, pelliccia sulle spalle
	var A:=C(0x9aa0a2); var O:=C(0xc99a45); gonna(C(0x6a6e70),O,1.05,.66,Vector2(.165,.13),Vector2(.215,.185),{n=16,f=5,pieghe=.03}); barba(C(0x9a6a3a),2.3)
	g.tubo([R(Vector3(0,1.72,-.004),.1,.118,O),R(Vector3(0,1.75,-.004),.1,.118,A),R(Vector3(0,1.83,-.01),.08,.095,A),R(Vector3(0,1.9,-.012),.035,.04,O),R(Vector3(0,1.98,-.012),.006,.006,O)],8,true,true,0,.1)
	for s in [-1,1]: g.scatola(T(s*.088,1.66,.02),Vector3(.016,.11,.07),A,H,.7)
	g.scatola(T(0,1.685,.128),Vector3(.02,.09,.014),A,H)
	for i in 14: var a:=TAU*i/14; g.sasso(T(sin(a)*.2*K,1.45+.02*(i%2),cos(a)*.13*K-.03,i).scaled_local(Vector3(.06,.045,.055)),C([0x5a4430,0x6d543a][i%2]),0,.3,i,w({spine_03=1}))
	for s in [-1,1]: g.tubo([[Vector3(s*.06,1.45,.12),Vector3(.02,0,0),Vector3(0,0,.012),C(0x9a6a3a),w({spine_03=1})],[Vector3(s*.075,1.26,.15),Vector3(.004,0,0),Vector3(0,0,.004),C(0x9a6a3a),w({spine_03=1})]].map(func(q): return [q[0],q[2],q[1],q[3],q[4]]),5)
func v_gargano(): # ricco e signore del bestiame: pelle di toro addosso, oro ai polsi, l'arco spezzato e la freccia ancora nel petto
	var N:=C(0x2c1f18); var O:=C(0xc99a45); var sp:=w({spine_03=1}); gonna(c.cam,O,1.05,.5,Vector2(.17,.145),Vector2(.27,.24),{n=16,f=6,pieghe=.05}); capelli(N,1.35,.1); barba(N,2.6)
	g.tubo([Y(1.53,.14,.13,-.05,C(0x4c382c),{spine_03=.8,neck_01=.2}),Y(1.45,.25,.18,-.05,C(0x3a2a22),{spine_03=1}),Y(1.28,.27,.2,-.05,C(0x4c382c),{spine_03=.6,spine_02=.4}),Y(1.18,.25,.19,-.05,C(0x3a2a22),{spine_02=1})],13,true,true,.05)
	g.tubo([R(Vector3(0,1.735,-.004),.1,.118,O),R(Vector3(0,1.775,-.006),.1,.117,O)],12)
	for s in [-1,1]: # le corna del suo primo toro
		g.tubo([[Vector3(s*.09,1.78,0),Vector3(0,.032,0),Vector3(0,0,.032),C(0xe6dcc2),H],[Vector3(s*.2,1.82,.02),Vector3(0,.028,0),Vector3(0,0,.028),C(0xe6dcc2),H],[Vector3(s*.27,1.92,.06),Vector3(0,.018,0),Vector3(0,0,.018),C(0xcbb98e),H],[Vector3(s*.25,2.04,.11),Vector3(0,.003,0),Vector3(0,0,.003),C(0x5a4632),H]],6)
	asta(Vector3(.07,1.36,.12),Vector3(.12,1.45,.52),.011,C(0x7a5230),sp); for i in 3: g.scatola(T(.12,1.45,.5,0,0,i*1.05),Vector3(.09,.006,.09),C(0x8fc04a),sp)
	asta(Vector3(-.16,1.05,-.2),Vector3(.02,1.45,-.24),.018,C(0x5a3a22),sp,.022); asta(Vector3(.06,1.5,-.24),Vector3(.3,1.78,-.2),.022,C(0x5a3a22),sp,.012)
func piume(s:float,k:Color,k2:Color): # ali al posto delle maniche: tre file di penne che pendono dal braccio
	var L:="l" if s>0 else "r"
	for f in 3:
		for i in 9:
			var x:=.24+i*.062; var q:=w({("upperarm_"+L):1}) if x<.47 else w({("lowerarm_"+L):1}); var l:=(.2+.13*f)*(1+.35*sin(i*.35)); var z:=-.07-.02*f; g.tubo([[Vector3(s*x,1.41,z),Vector3(.034,0,0),Vector3(0,0,.008),k,q],[Vector3(s*(x+.03),1.41-l*.6,z-.03),Vector3(.04,0,0),Vector3(0,0,.007),k if f<2 else k2,q],[Vector3(s*(x+.06),1.41-l,z-.05),Vector3(.006,0,0),Vector3(0,0,.004),k2,q]],4)
func v_berta(): # un compagno di Diomede, rimasto a meta' fra uomo e uccello
	var B:=C(0xe4e1d8); var S:=C(0x4c4a48); var O:=C(0xa8743a); gonna(C(0xc9c3b4),S,1.03,.62,Vector2(.16,.125),Vector2(.23,.2),{n=14,f=4,pieghe=.09})
	g.tubo([R(Vector3(0,1.7,-.01),.092,.112,S),R(Vector3(0,1.78,-.014),.09,.11,S),R(Vector3(0,1.84,-.02),.055,.07,S)],9)
	g.tubo([[Vector3(0,1.69,.09),Vector3(.042,0,0),Vector3(0,.036,0),C(0xd9a84a),H],[Vector3(0,1.675,.2),Vector3(.024,0,0),Vector3(0,.026,0),C(0xd9a84a),H],[Vector3(0,1.64,.27),Vector3(.014,0,0),Vector3(0,.02,0),C(0x3a3028),H],[Vector3(0,1.61,.275),Vector3(.003,0,0),Vector3(0,.003,0),C(0x3a3028),H]],6) # becco a uncino
	for i in 6: g.sasso(T(0,1.86+.03*sin(i*.6),-.0-.035*i,-.4).scaled_local(Vector3(.012,.075,.03)),S if i%2 else B,0,.1,i,H) # la cresta dell'elmo, che adesso e' di penne
	for i in 16: var a:=TAU*i/16; g.sasso(T(sin(a)*.19*K,1.44+.02*(i%2),cos(a)*.13*K-.03,0,a).scaled_local(Vector3(.045,.07,.03)),B if i%2 else S,0,.15,i,w({spine_03=1}))
	for s in [-1,1]: piume(s,B,S)
	for i in 5: g.tubo([[Vector3((i-2)*.045,1.0,-.13),Vector3(.03,0,0),Vector3(0,0,.01),B,w({pelvis=1})],[Vector3((i-2)*.075,.62-.03*absi(i-2),-.26),Vector3(.035,0,0),Vector3(0,0,.006),S,w({pelvis=1})]],4)
func v_decollato(): # il forzato senza testa del Cretaccio: la porta in mano, per i capelli
	var S:=C(0x5a1410); g.tubo([R(Vector3(0,1.5,-.02),.06,.066,c.pel,w({neck_01=1})),R(Vector3(0,1.555,-.008),.058,.064,S,w({neck_01=1})),R(Vector3(0,1.562,-.008),.02,.02,C(0xd9cbb0),w({neck_01=1}))],9)
	gonna(c.cam,C(0x6d6756),1.04,.74,Vector2(.16,.13),Vector2(.2,.18),{n=12,f=3,frangia=.07}); var m:=w({hand_l=1}); var o:=Vector3(1.02,1.42,-.05)
	g.sasso(Transform3D(Basis(Vector3.BACK,PI/2).scaled_local(Vector3(.085,.115,.1)),o),c.pel,1,.06,3,m); g.sasso(Transform3D(Basis().scaled(Vector3(.07,.1,.1)),o+Vector3(-.06,0,-.02)),C(0x2a2018),1,.18,4,m); asta(o-Vector3(.05,0,0),Vector3(.78,1.43,-.05),.02,C(0x2a2018),m,.03)
	for s in [-1,1]: g.sasso(T(o.x+.0,o.y+s*.036,o.z+.09).scaled_local(Vector3(.016,.02,.012)),Color(2.2,1.6,.5),0,0,0,m)
	g.scatola(T(o.x+.055,o.y,o.z+.085),Vector3(.014,.06,.02),C(0x20100c),m); g.sasso(T(o.x+.03,o.y,o.z+.1).scaled_local(Vector3(.03,.016,.024)),c.pel,0,0,0,m)
	for s in [-1,1]: toro(T(s*.09,.14,-.02,PI/2),.062,.014,9,C(0x3a3734),w({("calf_"+("l" if s>0 else "r")):1}))
	for i in 5: toro(T(-.13-.02*(i%2),.1-.012*i,-.05-i*.045,PI/2 if i%2 else 0.0),.02,.007,6,C(0x3a3734),w({calf_r=1}))
func v_diomede(): # bronzo sbalzato, elmo crestato col fuoco di Atena, lo scudo tondo al braccio
	var O:=C(0xe0b04a); var A:=C(0xb07c34); var N:=C(0x7a5424); var X:=C(0x8a2018); var sp:=w({spine_03=1}); gonna(C(0x5a2a1c),O,1.03,.6,Vector2(.17,.14),Vector2(.25,.22),{n=16,f=4,pieghe=.1}); barba(C(0x3a2418),1.5)
	g.tubo([Y(1.0,.168,.135,-.02,N,{pelvis=1}),Y(1.09,.16,.13,-.018,A,{spine_01=1}),Y(1.2,.178,.145,-.015,A,{spine_02=1}),Y(1.33,.205,.165,-.012,A,{spine_03=1}),Y(1.42,.2,.15,-.025,A,{spine_03=1}),Y(1.48,.13,.115,-.03,O,{spine_03=1})],12)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; var br:=w({("upperarm_"+L):1}); g.sasso(T(s*.075,1.36,.165).scaled_local(Vector3(.085,.055,.04)),O,1,0,0,sp); g.sasso(T(s*.045,1.2,.15).scaled_local(Vector3(.04,.035,.025)),O,1,0,0,w({spine_02=1})); g.sasso(T(s*.25,1.475,-.05).scaled_local(Vector3(.12,.08,.12)),A,1,0,0,br); g.sasso(T(s*.25,1.52,-.05).scaled_local(Vector3(.05,.05,.05)),O,1,0,0,br)
		var ga:=w({("calf_"+L):1}); g.tubo([[Vector3(s*.09,.47,.01),Vector3(0,0,.08),Vector3(.072,0,0),O,ga],[Vector3(s*.09,.32,0),Vector3(0,0,.085),Vector3(.075,0,0),A,ga],[Vector3(s*.09,.12,-.015),Vector3(0,0,.058),Vector3(.052,0,0),O,ga]],8)
		g.scatola(T(s*.072,1.645,.062,0,-s*.3),Vector3(.016,.15,.08),A,H,.8) # paragnatidi
	for i in 11: var a:=TAU*(i+.5)/11; g.scatola(T(sin(a)*.17*K,.93,cos(a)*.14*K-.02,0,a),Vector3(.07,.17,.012),C(0x6a3a20) if i%2 else O,w({pelvis=1}))
	g.tubo([R(Vector3(0,1.7,-.01),.104,.125,O),R(Vector3(0,1.74,-.01),.106,.128,A),R(Vector3(0,1.82,-.014),.09,.108,A),R(Vector3(0,1.88,-.018),.04,.05,O)],11); g.scatola(T(0,1.675,.125),Vector3(.02,.1,.016),O,H,.7)
	for i in 11: var u:=i/10.0; var a:=lerpf(.75,-1.5,u); g.sasso(T(0,1.79+cos(a)*.17,sin(a)*.17-.02,a).scaled_local(Vector3(.022,.075,.032)),X if i%2 else C(0xa83020),0,.1,i,H) # cresta
	for i in 5: g.cono(T(0,1.95+.02*(i%2),.06-.045*i,-.3-.12*i),.03,.0,.2+.05*(i%3),Color(5,2.2,.5) if i%2 else Color(4,1.2,.2),5,H) # il fuoco che non si spegne
	var sc:=w({lowerarm_l=1}); var q:=T(.6,1.53,-.07) # scudo
	g.tubo([[q*Vector3(0,0,0),Vector3(0,0,.46),Vector3(.46,0,0),N,sc],[q*Vector3(0,.03,0),Vector3(0,0,.47),Vector3(.47,0,0),O,sc],[q*Vector3(0,.05,0),Vector3(0,0,.4),Vector3(.4,0,0),A,sc],[q*Vector3(0,.1,0),Vector3(0,0,.22),Vector3(.22,0,0),A,sc],[q*Vector3(0,.12,0),Vector3(0,0,.2),Vector3(.2,0,0),X,sc],[q*Vector3(0,.15,0),Vector3(0,0,.06),Vector3(.06,0,0),O,sc]],16)
	for i in 8: var a:=TAU*i/8; g.sasso(Transform3D(Basis().scaled(Vector3(.035,.02,.035)),q*Vector3(sin(a)*.32,.075,cos(a)*.32)),O,0,0,i,sc)
	for s in [-1,1]: g.tubo([[Vector3(s*.17,1.46,-.13),Vector3(.07,0,0),Vector3(0,0,.014),X,sp],[Vector3(s*.19,1.1,-.2),Vector3(.12,0,0),Vector3(0,0,.014),X,w({spine_02=1})],[Vector3(s*.17,.55,-.27),Vector3(.15,0,0),Vector3(0,0,.014),C(0x5a140e),w({pelvis=1})]],4)
func v_eremita():
	gonna(c.cal,C(0x857a62),1.05,.1,Vector2(.15,.125),Vector2(.26,.25),{n=16,f=8,pieghe=.05,frangia=.04}); barba(C(0xe4e0d6),3.0); capelli(C(0xe4e0d6),1.35,.09,false); asta(Vector3(-.15,1.04,.09),Vector3(-.13,.6,.13),.012,C(0x6a5a44),w({pelvis=1})); for i in 5: g.sasso(T(-.14,.62+i*.07,.13).scaled_local(Vector3.ONE*.018),C(0x4a3626),0,0,i,w({pelvis=1}))
func v_custode():
	gonna(c.cal,C(0x2a2630),1.05,.1,Vector2(.155,.13),Vector2(.25,.24),{n=16,f=8,pieghe=.04}); barba(C(0xd9d4cc),2.0); capelli(C(0xd9d4cc),1.6,.08,false); g.tubo([R(Vector3(0,1.79,-.012),.078,.092,C(0x1c181e)),R(Vector3(0,1.835,-.014),.07,.082,C(0x1c181e))],10)
	g.scatola(T(0,1.25,.13),Vector3(.09,.42,.015),c.fas,w({spine_02=1})); g.sasso(T(.0,1.33,.15).scaled_local(Vector3(.045,.04,.03)),C(0xb5b0a4),1,.2,3,w({spine_03=1}))
func v_biancal():
	gonna(c.cal,C(0xc8d6ea),1.06,.05,Vector2(.142,.118),Vector2(.32,.31),{n=18,f=10,pieghe=.06,curva=1.2}); capelli(C(0xcdb98a),1.0,.095); corona(C(0xd9c88a),8,.045)
func v_rocco(): fascia_testa(C(0xc4281e)); capelli(C(0x2a1c18),1.6,.08,false); barba(C(0x2a1c18),.6); fazzoletto(0xc4281e)
func v_paladino(): # pupo di Canosa: corazza d'alpacca sbalzata, gonnellino, elmo col pennacchio, il ferro in testa
	var A:=C(0xc9c3a4); var O:=C(0xd09a3a); var P:=C(0xa8202a); var sp:=w({spine_03=1}); gonna(P,O,1.04,.6,Vector2(.165,.13),Vector2(.24,.21),{n=16,f=5,pieghe=.09})
	g.tubo([Y(1.0,.165,.128,-.02,O,{pelvis=1}),Y(1.1,.16,.13,-.02,A,{spine_01=1}),Y(1.28,.195,.158,-.02,A,{spine_02=.4,spine_03=.6}),Y(1.42,.2,.145,-.025,A,{spine_03=1}),Y(1.475,.13,.115,-.03,O,{spine_03=1})],12)
	g.scatola(T(0,1.27,.145,-.05),Vector3(.022,.24,.02),O,sp); for i in 3: for s in [-1,1]: g.scatola(T(s*.07,1.2+i*.075,.132,0,s*.4,s*.7),Vector3(.09,.014,.014),O,sp)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; var br:=w({("upperarm_"+L):1}); g.sasso(T(s*.235,1.475,-.05).scaled_local(Vector3(.1,.075,.1)),A,1,0,0,br); g.sasso(T(s*.235,1.51,-.05).scaled_local(Vector3(.05,.05,.05)),O,1,0,0,br)
		g.tubo([[Vector3(s*.53,1.44,-.07),Vector3(0,.052,0),Vector3(0,0,.052),A,w({("lowerarm_"+L):1})],[Vector3(s*.69,1.44,-.07),Vector3(0,.044,0),Vector3(0,0,.044),O,w({("lowerarm_"+L):1})]],8)
		var ga:=w({("calf_"+L):1}); g.tubo([[Vector3(s*.09,.42,.0),Vector3(0,0,.066),Vector3(.062,0,0),O,ga],[Vector3(s*.09,.3,-.01),Vector3(0,0,.068),Vector3(.06,0,0),A,ga],[Vector3(s*.09,.13,-.02),Vector3(0,0,.05),Vector3(.046,0,0),A,ga]],8)
		g.scatola(T(s*.084,1.66,.03),Vector3(.014,.12,.09),A,H,.75); g.sasso(T(s*.092,1.7,.05).scaled_local(Vector3.ONE*.018),O,1,0,0,H) # guance e rosette
		g.scatola(T(s*.05,1.655,.107),Vector3(.026,.02,.008),C(0xb8473a),H) # il rosso dipinto sulle guance
		asta(Vector3(s*.006,1.636,.118),Vector3(s*.055,1.65,.1),.009,C(0x20140f),H,.002,5) # baffi dipinti
	g.tubo([R(Vector3(0,1.725,-.004),.098,.118,O),R(Vector3(0,1.755,-.004),.1,.118,A),R(Vector3(0,1.82,-.01),.082,.097,A),R(Vector3(0,1.875,-.014),.03,.036,O)],10,true,true,0,.1); g.scatola(T(0,1.74,.115,.25),Vector3(.1,.05,.014),O,H,.4)
	asta(Vector3(0,1.86,-.014),Vector3(0,2.35,-.014),.008,C(0x3a3a3c),H,.008,5); toro(T(0,2.38,-.014),.03,.007,9,C(0x3a3a3c),H) # il ferro, col gancio
	for i in 7: var u:=i/6.0; g.sasso(T(0,1.9+.12*sin(u*2.6),-.03-.24*u,u).scaled_local(Vector3(.028,.05,.05)*(1.1-.5*u)),P if i%2 else C(0xc4323a),0,.15,i,H) # pennacchio
	for s in [-1,1]: g.tubo([[Vector3(s*.16,1.44,-.12),Vector3(.05,0,0),Vector3(0,0,.012),P,sp],[Vector3(s*.17,1.1,-.17),Vector3(.09,0,0),Vector3(0,0,.012),P,w({spine_02=1})],[Vector3(s*.15,.8,-.2),Vector3(.11,0,0),Vector3(0,0,.012),C(0x7a1620),w({pelvis=1})]],4)
func v_puparo(): # grembiule di cuoio, maniche rimboccate, coppola, un rocchetto di filo in cintura
	var N:=C(0xcfc6b8); var S:=C(0x4a3f38); capelli(N,1.62,.08,false); barba(N,1.1); g.tubo([R(Vector3(0,1.76,-.002),.094,.114,S),R(Vector3(0,1.79,.01),.118,.142,S),R(Vector3(0,1.83,-.01),.09,.1,S)],10); g.scatola(T(0,1.77,.13,.2),Vector3(.13,.012,.06),S,H)
	g.scatola(T(0,1.2,.135,-.04),Vector3(.24,.36,.014),C(0x6a4428),w({spine_02=1})); gonna(C(0x6a4428),C(0x5a3820),1.03,.55,Vector2(.166,.145),Vector2(.2,.19),{n=14,f=4,spacco=true}); bretelle(C(0x2a1c14))
	g.tubo([[Vector3(-.15,.98,.1),Vector3(.03,0,0),Vector3(0,0,.03),C(0xb08a48),w({pelvis=1})],[Vector3(-.15,.92,.1),Vector3(.03,0,0),Vector3(0,0,.03),C(0xe8e0cc),w({pelvis=1})]],7)
func v_carceriere(): # grembiule di cuoio, cappuccio, le chiavi di tutte le celle
	var N:=C(0x2a2018); var F:=C(0x5a5650); gonna(N,C(0x1c1612),1.05,.55,Vector2(.175,.16),Vector2(.24,.21),{n=14,f=4}); g.scatola(T(0,.86,.2,-.06),Vector3(.3,.52,.025),C(0x5a3a22),w({pelvis=1})); g.scatola(T(0,1.24,.185),Vector3(.26,.3,.025),C(0x5a3a22),w({spine_02=1}))
	g.tubo([R(Vector3(0,1.5,-.03),.13,.12,N,w({spine_03=.5,neck_01=.5})),R(Vector3(0,1.6,-.02),.105,.12,N),R(Vector3(0,1.74,-.01),.108,.128,N),R(Vector3(0,1.85,-.03),.07,.09,N),R(Vector3(0,1.9,-.06),.02,.03,N)],10); g.scatola(T(0,1.69,.115),Vector3(.13,.035,.03),C(0x0b080b),H)
	for s in [-1,1]: g.scatola(T(s*.034,1.69,.132),Vector3(.028,.016,.014),Color(0,0,0,0),H)
	toro(T(-.2,.98,.1,0,.6),.075,.009,12,F,w({pelvis=1}))
	for i in 7: var a:=-2.4+i*.28; var p:=Vector3(-.2+sin(a)*.08,.9-.03*(i%2),.12+.02*(i%3)); asta(p,p-Vector3(0,.12,0),.007,C([0x6a6660,0x9a7a3a][i%2]),w({pelvis=1})); g.scatola(T(p.x+.014,p.y-.11,p.z),Vector3(.03,.025,.008),F,w({pelvis=1}))
	for i in 12: var a:=TAU*i/12; toro(T(sin(a)*.2*K,1.4-.16*cos(a*.5)*signf(sin(a)),cos(a)*.15*K-.02,a,PI/2*(i%2)),.03,.009,6,F,w({spine_03=1}))
func v_dragut(): # turbante con la gemma, caffettano aperto, barba a punta
	var O:=C(0xe0b04a); var V:=C(0x1f4a44); gonna(V,O,1.05,.42,Vector2(.165,.13),Vector2(.26,.23),{n=16,f=5,spacco=true,pieghe=.05}); barba(C(0x241a16),1.9); g.tubo([Y(.98,.176,.142,-.025,C(0xc9942e),{pelvis=.7,spine_01=.3}),Y(1.1,.17,.136,-.016,C(0xa8741e),{spine_01=1})],12)
	for i in 4: var y:=1.745+i*.045; g.tubo([R(Vector3(.004*(i%2),y,-.008),.122-.012*absi(i-1),.142-.012*absi(i-1),C(0xf1ebe0)),R(Vector3(-.004*(i%2),y+.045,-.01),.116-.02*i,.134-.02*i,C(0xd8cfbc))],11,true,true,.05)
	g.cono(T(0,1.9,-.012),.055,.012,.11,C(0x8a1f1c),8,H); g.sasso(T(0,1.8,.135).scaled_local(Vector3(.024,.03,.014)),C(0x2fa08a),0,0,0,H); g.tubo([[Vector3(0,1.82,.13),Vector3(.012,0,0),Vector3(0,0,.004),C(0xf1ebe0),H],[Vector3(.01,1.98,.1),Vector3(.03,0,0),Vector3(0,0,.004),C(0xf1ebe0),H],[Vector3(.02,2.08,.02),Vector3(.004,0,0),Vector3(0,0,.002),C(0xf1ebe0),H]],4)
	for s in [-1,1]:
		for i in 5: g.scatola(T(s*.05,1.42-i*.075,.128),Vector3(.045,.012,.014),O,w({spine_03=1-i*.2,spine_01=i*.2+.001}))
		g.sasso(T(s*.235,1.475,-.05).scaled_local(Vector3(.095,.045,.095)),O,1,0,0,w({("upperarm_"+("l" if s>0 else "r")):1}))
func v_rotari(): # il re sul coperchio della tomba: corona, manto di pietra, scudo tondo
	var A:=C(0xb4a98f); var B2:=C(0x8c8068); var O:=C(0xc9a04a); var M2:=C(0x8a2a26); gonna(A,B2,1.05,.3,Vector2(.17,.14),Vector2(.27,.25),{n=14,f=5,pieghe=.09}); barba(C(0xd8cdb4),3.2)
	g.tubo([R(Vector3(0,1.73,-.006),.102,.12,O),R(Vector3(0,1.79,-.008),.106,.124,O)],12); for i in 8: var a:=TAU*i/8; g.scatola(T(sin(a)*.1,1.83,cos(a)*.118-.008,0,a),Vector3(.035,.07 if i%2 else .1,.014),O,H,.4)
	for i in 14: var a:=TAU*i/14; g.sasso(T(sin(a)*.21*K,1.45+.02*(i%2),cos(a)*.14*K-.03,i).scaled_local(Vector3(.065,.05,.06)),C([0x9a8e74,0xb4a98f][i%2]),0,.3,i,w({spine_03=1}))
	var sc:=w({lowerarm_l=1}); var q:=T(.6,1.53,-.07); g.tubo([[q*Vector3.ZERO,Vector3(0,0,.4),Vector3(.4,0,0),B2,sc],[q*Vector3(0,.05,0),Vector3(0,0,.38),Vector3(.38,0,0),M2,sc],[q*Vector3(0,.09,0),Vector3(0,0,.1),Vector3(.1,0,0),O,sc],[q*Vector3(0,.15,0),Vector3(0,0,.03),Vector3(.03,0,0),O,sc]],10,true,true,.04)
	for s in [-1,1]: g.tubo([[Vector3(s*.16,1.46,-.14),Vector3(.08,0,0),Vector3(0,0,.02),M2,w({spine_03=1})],[Vector3(s*.19,1.0,-.21),Vector3(.13,0,0),Vector3(0,0,.02),M2,w({spine_01=1})],[Vector3(s*.18,.3,-.3),Vector3(.17,0,0),Vector3(0,0,.02),M2.darkened(.25),w({pelvis=1})]],4,true,true,.03) # sulla pietra resta la pittura rossa
func v_orco(): # l'orco delle pietre grandi: setole, zanne, una pelle di pecora in vita
	var N:=C(0x2a1c14); gonna(C(0xb8a888),C(0x8a7a5e),1.02,.62,Vector2(.18,.17),Vector2(.25,.24),{n=13,f=3,frangia=.1}); capelli(N,1.38,.11); barba(N,2.2)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; g.cono(T(s*.035,1.612,.13,.15),.014,.0,.075,C(0xf0e6cc),5,H); g.sasso(T(s*.06,1.72,.1).scaled_local(Vector3(.05,.03,.035)),c.pel,0,.1,0,H); g.sasso(T(s*.098,1.69,-.01).scaled_local(Vector3(.03,.05,.025)),c.pel,0,0,0,H)
		g.sasso(T(s*.23,1.48,-.05).scaled_local(Vector3(.13,.1,.12)),C(0x7a5c40),1,.12,s+2,w({("upperarm_"+L):.8,"spine_03":.2})); g.sasso(T(s*.09,.06,.06).scaled_local(Vector3(.075,.05,.13)),c.pel,1,.06,0,w({("foot_"+L):1}))
		for i in 6: var a:=i*1.05; g.cono(T(s*(.2+.03*sin(a)),1.52+.03*cos(a),-.06+.05*sin(a*2),-.5,0,-s*.5),.014,.0,.1,N,4,w({("upperarm_"+L):1}))
	g.sasso(T(0,1.665,.135).scaled_local(Vector3(.045,.04,.045)),c.pel.lightened(.05),1,.05,0,H); for i in 5: g.sasso(T(.16-.08*i,1.33-.012*absi(i-2),.19).scaled_local(Vector3.ONE*.028),C(0xe8dec4),0,.2,i,w({spine_03=1})) # collana di denti
	for i in 12: g.cono(T(g.rng.randf_range(-.13,.13),g.rng.randf_range(1.15,1.45),-.16,-1.9),.012,.0,.1,N,4,w({spine_02=1}))
func v_serpe(): # testa di serpente su un collo lungo, le spire al posto della veste
	var V:=C(0x4a6a54); var S2:=C(0x2f463a); var P2:=C(0xc9b06a); gonna(V,S2,1.05,.12,Vector2(.16,.13),Vector2(.27,.26),{n=14,f=7,pieghe=.05,righe=P2.darkened(.25)})
	var L:=[]; for q in [[1.44,-.03,.1],[1.55,-.03,.085],[1.68,.01,.078],[1.8,.06,.08],[1.88,.12,.1]]: L.append(R(Vector3(0,q[0],q[1]),q[2],q[2]*.9,V if L.size()%2 else S2,w({neck_01=1}) if q[0]<1.6 else null))
	g.tubo(L,10); g.tubo([[Vector3(0,1.9,.06),Vector3(.085,0,0),Vector3(0,.07,0),V,H],[Vector3(0,1.91,.16),Vector3(.125,0,0),Vector3(0,.075,0),V,H],[Vector3(0,1.88,.28),Vector3(.09,0,0),Vector3(0,.052,0),S2,H],[Vector3(0,1.86,.38),Vector3(.05,0,0),Vector3(0,.03,0),V,H]],9)
	g.tubo([[Vector3(0,1.83,.12),Vector3(.09,0,0),Vector3(0,.025,0),P2,H],[Vector3(0,1.79,.27),Vector3(.065,0,0),Vector3(0,.018,0),P2,H],[Vector3(0,1.775,.35),Vector3(.035,0,0),Vector3(0,.01,0),P2,H]],7)
	for s in [-1,1]: g.sasso(T(s*.085,1.94,.2).scaled_local(Vector3(.022,.026,.03)),Color(0,0,0,0),0,0,0,H); g.cono(T(s*.04,1.84,.33,PI),.01,.0,.07,C(0xf4ecd8),4,H); g.tubo([[Vector3(s*.004,1.81,.36),Vector3(.006,0,0),Vector3(0,.004,0),C(0xb3261e),H],[Vector3(s*.03,1.79,.52),Vector3(.004,0,0),Vector3(0,.003,0),C(0xb3261e),H]],4)
	for i in 6: g.scatola(T(0,1.97-.05*i,.1-.045*i-(.02*i if i>2 else 0.0),-.5),Vector3(.016,.075,.05),P2,H,.3) # cresta
	for i in 5: g.tubo([Y(1.1+i*.07,.165+.006*i,.13,-.012,P2 if i%2 else V,{spine_02=1}),Y(1.135+i*.07,.17+.006*i,.134,-.012,P2 if i%2 else V,{spine_02=1})],11)
	var c2:=w({pelvis=1}); g.tubo([[Vector3(0,.3,-.2),Vector3(.13,0,0),Vector3(0,.13,0),V,c2],[Vector3(.05,.14,-.5),Vector3(.1,0,0),Vector3(0,.1,0),S2,c2],[Vector3(-.12,.1,-.8),Vector3(.075,0,0),Vector3(0,.075,0),V,c2],[Vector3(.08,.08,-1.1),Vector3(.045,0,0),Vector3(0,.045,0),S2,c2],[Vector3(0,.08,-1.35),Vector3(.005,0,0),Vector3(0,.005,0),V,c2]],8)
func v_almissa(): # il corsaro nel suo sudario, con le bende sciolte e la candela ancora attaccata al petto
	var B2:=C(0xe4dcc8); var B3:=C(0xc0b69c); gonna(B2,B3,1.05,.5,Vector2(.165,.13),Vector2(.23,.21),{n=14,f=5,frangia=.12}); barba(C(0x4a2a1a),1.6)
	for i in 6: var y:=1.12+i*.062; g.tubo([[Vector3(0,y+.025,-.012),Vector3(0,.02,.145),Vector3(.186+.004*i,.012*(1 if i%2 else -1),0),B2 if i%2 else B3,w({spine_02=1} if i<4 else {spine_03=1})],[Vector3(0,y+.055,-.013),Vector3(0,.02,.146),Vector3(.188+.004*i,.012*(1 if i%2 else -1),0),B2 if i%2 else B3,w({spine_02=1} if i<4 else {spine_03=1})]],12)
	g.tubo([R(Vector3(0,1.73,-.004),.094,.115,C(0x5a1c18)),R(Vector3(0,1.79,-.008),.09,.11,C(0x7a2620)),R(Vector3(0,1.84,-.014),.05,.06,C(0x5a1c18))],10); g.tubo([[Vector3(.05,1.74,-.12),Vector3(.02,0,0),Vector3(0,.012,0),C(0x7a2620),H],[Vector3(.12,1.62,-.2),Vector3(.018,0,0),Vector3(0,.006,0),C(0x7a2620),H]],4)
	for s in [-1,1]: g.tubo([[Vector3(s*.2,1.4,-.1),Vector3(.03,0,0),Vector3(0,0,.004),B2,w({spine_03=1})],[Vector3(s*.27,1.05,-.2),Vector3(.026,0,0),Vector3(0,0,.004),B3,w({spine_01=1})],[Vector3(s*.24,.72,-.26),Vector3(.01,0,0),Vector3(0,0,.003),B2,w({pelvis=1})]],4)
	g.tubo([R(Vector3(.06,1.36,.15),.018,.018,C(0xf4ecd8),w({spine_03=1})),R(Vector3(.06,1.46,.16),.016,.016,C(0xf4ecd8),w({spine_03=1}))],6); g.cono(T(.06,1.46,.16),.012,.0,.05,Color(5,2.6,.7),5,w({spine_03=1}))
func _cavalletta(gr:float): # testa, ali e zampe da salto. gr: quanto e' grande cio' che gli e' cresciuto addosso
	var V:=C(0x9aa052) if t=="cavalletta" else C(0xa8b456); var S2:=V.darkened(.35); var P2:=C(0xd0b060); var sp:=w({spine_03=1}); var pe:=w({pelvis=1})
	g.tubo([[Vector3(0,1.52,-.03),Vector3(.075,0,0),Vector3(0,0,.08),S2,w({neck_01=1})],[Vector3(0,1.62,-.02),Vector3(.1,0,0),Vector3(0,.02,.11),V,H],[Vector3(0,1.76,.02),Vector3(.092,0,0),Vector3(0,.03,.115),V,H],[Vector3(0,1.86,.06),Vector3(.06,0,0),Vector3(0,.05,.06),S2,H],[Vector3(0,1.89,.09),Vector3(.02,0,0),Vector3(0,.02,.02),S2,H]],8)
	g.tubo([[Vector3(0,1.76,.09),Vector3(.075,0,0),Vector3(0,.06,0),V,H],[Vector3(0,1.66,.16),Vector3(.066,0,0),Vector3(0,.05,.02),V,H],[Vector3(0,1.55,.15),Vector3(.05,0,0),Vector3(0,.03,.03),P2,H]],7)
	for s in [-1,1]:
		var L:="l" if s>0 else "r"; var th:=w({("thigh_"+L):.35,"pelvis":.65}); g.sasso(T(s*.098,1.77,.06).scaled_local(Vector3(.042,.066,.056)),Color(0,0,0,0),1,0,0,H); g.cono(T(s*.03,1.53,.17,2.6,0,-s*.35),.018,.0,.085,S2,4,H) # occhi, mandibole
		g.tubo([[Vector3(s*.035,1.86,.1),Vector3(.009,0,0),Vector3(0,.009,0),S2,H],[Vector3(s*.1*gr,2.02*lerpf(1,gr,.1),.22*gr),Vector3(.006,0,0),Vector3(0,.006,0),P2,H],[Vector3(s*.2*gr,2.0,.44*gr),Vector3(.002,0,0),Vector3(0,.002,0),S2,H]],4)
		for z in 2: var ka:=C(0x8a7a44) if z==0 else C(0xb8b070); var a:=Vector3(s*(.05+.05*z),1.42,-.13); var b:=Vector3(s*(.17+.13*z)*gr,1.0-.08*z,-.34-.05*z); var e:=Vector3(s*(.12+.16*z)*gr,.52-.12*gr+.14*z,-.42*gr-.04*z); g.tubo([[a,Vector3(.03,0,0),Vector3(0,.004,.008),ka,sp],[b,Vector3(.085*gr,.0,-.02),Vector3(0,.004,.006),ka.lightened(.08),sp],[e,Vector3(.04*gr,0,0),Vector3(0,.003,.004),ka.darkened(.15),w({spine_01=.6,pelvis=.4})]],5)
		var q:=Vector3(s*.15,.98,-.1); var gi:=Vector3(s*.33*lerpf(1,gr,.5),1.32*lerpf(1,gr,.35),-.46*gr); var pi:=Vector3(s*.3*lerpf(1,gr,.5),.06,-.62*gr) # la zampa da salto, piegata alta dietro la schiena
		g.tubo([[q,Vector3(.05,0,0),Vector3(0,.03,.05),V,th],[q.lerp(gi,.35),Vector3(.062,0,0),Vector3(0,.05,.06),V,th],[gi,Vector3(.024,0,0),Vector3(0,.02,.024),S2,pe]],6); g.tubo([[gi,Vector3(.022,0,0),Vector3(0,0,.022),S2,pe],[pi,Vector3(.012,0,0),Vector3(0,0,.012),P2,pe]],5)
		for i in 5: g.cono(T(lerpf(gi.x,pi.x,.25+i*.14),lerpf(gi.y,pi.y,.25+i*.14),lerpf(gi.z,pi.z,.25+i*.14)-.02,-1.9),.009,.0,.06,S2,3,pe)
	for i in 5: g.tubo([Y(1.08+i*.075,.158+.006*i,.125,-.012,P2 if i%2 else V,{spine_02=1}),Y(1.12+i*.075,.164+.006*i,.13,-.012,P2 if i%2 else V,{spine_02=1})],10) # il ventre ad anelli
func v_cavalletta(): # un mietitore, e quello che gli e' entrato dentro
	gonna(c.cal,c.cal.darkened(.15),1.03,.7,Vector2(.155,.125),Vector2(.2,.17),{n=12,f=3,frangia=.09}); _cavalletta(1.0); var p:=C(0xc9a85e)
	for i in 12: var a:=g.rng.randf()*TAU; asta(Vector3(sin(a)*.17,1.44,cos(a)*.12-.03),Vector3(sin(a)*.27,1.36+g.rng.randf()*.16,cos(a)*.2-.03),.006,p,w({spine_03=1}),.001,3) # paglia dal colletto
func v_locusta(): # la madre: ventre gonfio dietro, ali fino a terra, spighe in testa
	_cavalletta(1.45); var V:=C(0xa8b456); var P2:=C(0xd0a840); var pe:=w({pelvis=1}); gonna(C(0x7f8f3a),C(0x5f6d2e),1.05,.4,Vector2(.16,.13),Vector2(.24,.22),{n=13,f=6,pieghe=.05,righe=P2.darkened(.2)})
	var L:=[]; for i in 8: var u:=i/7.0; var r:=.1+.13*sin(u*PI*.9); L.append([Vector3(0,.95-.55*u,-.12-.95*u),Vector3(r,0,0),Vector3(0,r*.85,r*.35),P2 if i%2 else V,pe])
	g.tubo(L,9)
	for i in 7: var a:=(i-3)*.38; var b:=Vector3(sin(a)*.09,1.86,.0); asta(b,b+Vector3(sin(a)*.12,.2-.02*absi(i-3),-.05),.006,P2,H,.004,3); g.sasso(T(b.x+sin(a)*.13,b.y+.25-.02*absi(i-3),b.z-.06,0,0,-a).scaled_local(Vector3(.02,.06,.02)),P2,0,.1,i,H)
func v_masnadiero(): # brigante alla macchia: cappello, tabarro verde, bandoliera
	_t_cappellaccio(C(0x7a2a1e)); barba(C(0x1c1512),1.5); mantellina(C(0x2f3f30),C(0x202c22),.55); gonna(C(0x2f3f30),C(0x202c22),1.03,.72,Vector2(.163,.13),Vector2(.205,.175),{n=13,f=4,spacco=true}); fazzoletto(0,C(0x7a2a1e))
	for i in 9: var u:=i/8.0; g.scatola(T(lerpf(.17,-.15,u)*K,lerpf(1.44,1.1,u),.135-.02*absf(u-.5),0,0,.85),Vector3(.05,.026,.022),C(0xb08a48) if i%2 else C(0x5a3a22),w({spine_03=1-u,spine_01=u+.001}))
func v_carbonaio(): # nero di fuliggine, il cappuccio di sacco e la gerla di braci sulla schiena
	var N:=C(0x1a1616); var B2:=Color(4.2,1.3,.25); gonna(C(0x4a3222),C(0x33241a),1.03,.42,Vector2(.18,.17),Vector2(.24,.23),{n=13,f=3,frangia=.06}); barba(C(0x120e0e),2.3)
	g.tubo([R(Vector3(0,1.56,-.05),.13,.12,C(0x4a3e30)),R(Vector3(0,1.7,-.03),.122,.135,C(0x5a4c3a)),R(Vector3(0,1.81,-.03),.1,.11,C(0x4a3e30)),R(Vector3(0,1.92,-.1),.03,.03,C(0x3a3026))],9,true,true,.05); g.scatola(T(0,1.69,.1),Vector3(.13,.13,.05),C(0x0c0808),H)
	for s in [-1,1]: g.scatola(T(s*.036,1.7,.13),Vector3(.034,.018,.014),Color(0,0,0,0),H)
	var sp:=w({spine_03=.7,spine_01=.3}); g.tubo([[Vector3(0,1.0,-.26),Vector3(.13,0,0),Vector3(0,0,.1),C(0x5a3f28),sp],[Vector3(0,1.25,-.3),Vector3(.19,0,0),Vector3(0,0,.14),C(0x6a4a2e),sp],[Vector3(0,1.55,-.33),Vector3(.23,0,0),Vector3(0,0,.17),C(0x5a3f28),sp]],9)
	for i in 14: var a:=i*2.4; g.sasso(T(cos(a)*.13*sqrt(i/14.0)*1.3,1.56+.05*sin(i*1.7),-.33+sin(a)*.1*sqrt(i/14.0)*1.3,i,a).scaled_local(Vector3.ONE*.062),B2 if i%2 else N,0,.2,i,sp)
	for q in [[.1,1.32,.15,.4,.16],[-.08,1.22,.165,-.5,.2],[.04,1.13,.17,.9,.13],[-.13,1.38,.12,.2,.12]]: g.scatola(T(q[0]*K,q[1],q[2]*K*.92,0,0,q[3]),Vector3(.013,q[4],.014),B2,w({spine_03=.5,spine_01=.5})) # le crepe accese
	for s in [-1,1]: var L:="l" if s>0 else "r"; g.sasso(T(s*.24,1.49,-.05).scaled_local(Vector3(.12,.09,.12)),N,1,.12,s+4,w({("upperarm_"+L):.8,"spine_03":.2}))
func v_converso(): # il laico che serve i frati: saio corto, tonsura mai fatta
	_b_saio(C(0)); barba(C(0x8a7c6a),1.7); capelli(C(0x8a7c6a),1.62,.08,false)
func v_doppio(): S_=Salva.nuova(); v_brigante() # nel bestiario; nel sogno mette le vesti di chi gioca (Nemico._specchiati)
func corna_montone(k:Color,r0:=.115): # due giri attorno alle orecchie
	for s in [-1,1]:
		var L:=[]
		for i in 11: var a:=.9-i*.62; var r:=r0*(1-.055*i); var d:=.036*(1-.075*i); L.append([Vector3(s*(.085+.0125*i),1.735+sin(a)*r,-.045-cos(a+.35)*r*.9+.03),Vector3(d,0,0),Vector3(0,cos(a),sin(a))*d,k if i%2 else k.darkened(.18),H])
		g.tubo(L,7)
func _t_montone(_ti:Color):
	var N:=C(0x231d2a); g.tubo([R(Vector3(0,1.735,-.004),.1,.118,C(0x4a3a30)),R(Vector3(0,1.765,-.004),.1,.118,C(0x4a3a30))],12); for i in 16: var a:=i*2.4; var u:=(i+.5)/16; g.sasso(T(sin(a)*.09*sqrt(1-u*u*.8),1.78+u*.075,cos(a)*.105*sqrt(1-u*u*.8)-.008).scaled_local(Vector3.ONE*.036),[N,C(0x2f2838)][i%2],0,.2,i,H)
	corna_montone(C(0xc9b48a))
func v_calcante(): # l'indovino: veste chiara fino ai piedi, barba lunga, la pelle del montone nero sulle spalle e le corna in testa
	gonna(c.cam,C(0x5a2f5e),1.05,.1,Vector2(.155,.13),Vector2(.27,.25),{n=16,f=8,pieghe=.06}); capelli(C(0xe4ddd0),1.3,.09); barba(C(0xe4ddd0),3.4); _t_montone(C(0))
	for r in 6:
		for i in 15: var a:=TAU*(i+.5*(r%2))/15; if absf(wrapf(a,-PI,PI))<.45: continue
		else: g.sasso(T(sin(a)*(.225-.004*r)*K,1.47-r*.075,cos(a)*.16*K-.03,i,a).scaled_local(Vector3(.056,.06,.042)),C([0x1c1822,0x2a2430,0x231d2a][(i+r)%3]),0,.3,i+r*20,w({("spine_03" if r<3 else "spine_02" if r<5 else "spine_01"):1}))
	for s in [-1,1]: g.sasso(T(s*.25,1.47,-.05).scaled_local(Vector3(.1,.065,.1)),C(0x231d2a),1,.2,s+3,w({("upperarm_"+("l" if s>0 else "r")):.7,"spine_03":.3}))
	for s in [-1,1]: g.tubo([[Vector3(s*.14,1.2,.15),Vector3(.045,0,0),Vector3(0,0,.03),C(0x231d2a),w({spine_02=1})],[Vector3(s*.13,.9,.19),Vector3(.03,0,0),Vector3(0,0,.022),C(0x231d2a),w({pelvis=1})],[Vector3(s*.13,.8,.2),Vector3(.028,0,0),Vector3(0,0,.02),C(0x8d7c60),w({pelvis=1})]],6)
func v_carmela(): # vestito da casa, grembiule, scialle leggero, la crocchia
	gonna(c.cal,C(0x5a4652),1.05,.3,Vector2(.15,.122),Vector2(.27,.26),{n=16,f=7,pieghe=.06}); gonna(C(0xe4d8bc),C(0xcfc0a0),1.04,.5,Vector2(.155,.13),Vector2(.2,.25),{n=14,f=4}); capelli(C(0x3a2a24),1.6,.085,false); g.sasso(T(0,1.72,-.15).scaled_local(Vector3(.055,.055,.05)),C(0x3a2a24),1,.12,1,H); fazzoletto(0,C(0x9c3a30))
func v_nicola(): _t_coppola(C(0)); barba(C(0xb8b0a6),.8); bretelle(C(0x2a2220))
func v_piccolo(): # il bambino che ha lanciato lo strummolo
	var N:=C(0x2a1c18); g.tubo([R(Vector3(0,1.72,-.02),.093,.108,N),R(Vector3(0,1.79,-.018),.083,.1,N),R(Vector3(0,1.842,-.018),.035,.045,N)],10); g.scatola(T(.02,1.785,.085,.5,0,.3),Vector3(.09,.04,.03),N,H,.4); bretelle(C(0x4a5a6a))
func v_nunziata(): # brigantessa: cappellaccio, treccia, gonna pesante, bandoliera
	_t_cappellaccio(C(0xa3221c)); capelli(C(0x1c1512),1.3,.088,false); gonna(C(0x3a2a24),C(0x5a2a20),1.04,.34,Vector2(.15,.122),Vector2(.26,.25),{n=16,f=6,pieghe=.06}); fazzoletto(0,C(0xa3221c))
	for i in 9: var u:=i/8.0; g.scatola(T(lerpf(.17,-.15,u)*K,lerpf(1.44,1.1,u),.14-.02*absf(u-.5),0,0,.85),Vector3(.05,.026,.022),C(0xb08a48) if i%2 else C(0x5a3a22),w({spine_03=1-u,spine_01=u+.001}))
func v_cataldo(): # trullaro: grembiule di cuoio, polvere di calce, coppola chiara
	barba(C(0xe4ddd0),1.0); bretelle(C(0x5a4030)); _t_coppola(C(0xa89c86)); gonna(C(0x7a5638),C(0x5a3c26),1.02,.52,Vector2(.155,.13),Vector2(.2,.24),{n=12,f=4}); for i in 8: g.sasso(T(-.16+.045*i,1.0+.11*(i%4),.15).scaled_local(Vector3(.022,.016,.008)),C(0xf2ede2),0,.2,i,w({spine_01=1}))
func v_esattore(): # l'uomo dei conti: marsina nera, parrucca, il registro sotto il braccio
	var N:=C(0x2a2a34); gonna(N,C(0x8a7a44),1.06,.5,Vector2(.165,.14),Vector2(.25,.22),{n=14,f=5,spacco=true}); capelli(C(0xe4ddd0),1.34,.1,false); g.tubo([R(Vector3(0,1.79,0),.15,.17,N),R(Vector3(0,1.805,0),.15,.17,N)],3); g.tubo([R(Vector3(0,1.8,-.01),.09,.11,N),R(Vector3(0,1.88,-.015),.07,.085,N)],9)
	for i in 5: g.sasso(T(0,1.44-.085*i,.155).scaled_local(Vector3(.013,.013,.01)),C(0xc9a84a),0,0,i,w({spine_03=1-i*.22,spine_01=i*.22+.001}))
	g.tubo([[Vector3(0,1.47,.12),Vector3(.05,0,0),Vector3(0,0,.014),C(0xe8e0cc),w({spine_03=1})],[Vector3(0,1.33,.15),Vector3(.065,0,0),Vector3(0,0,.014),C(0xd8cfb8),w({spine_03=1})]],5)
	g.scatola(T(.24*K,1.14,.02,0,0,.1),Vector3(.06,.3,.22),C(0x6a2430),w({spine_02=1})); g.scatola(T(.245*K,1.14,.035,0,0,.1),Vector3(.045,.28,.215),C(0xe0d6bc),w({spine_02=1}))
func v_pastore():
	barba(C(0xa89c8a),1.3); _b_pastore(C(0x7a5a34)); _t_coppola(C(0x3a3028))
func v_campanaro():
	capelli(C(0xb8b0a6),1.6,.08,false); barba(C(0xb8b0a6),1.9); fazzoletto(0x3a4a5a); gonna(c.gil,c.gil,1.03,.7,Vector2(.165,.14),Vector2(.215,.19),{n=14,f=4,spacco=true})
	var S:=C(0x3a3028); g.tubo([R(Vector3(0,1.76,-.002),.094,.114,S),R(Vector3(.0,1.79,.01),.115,.14,S),R(Vector3(0,1.83,-.01),.09,.1,S)],10); g.scatola(T(0,1.77,.13,.2),Vector3(.13,.012,.06),S,H)
func v_donato():
	barba(C(0xd9d2c6),1.3); bretelle(C(0x2a2220)); var S:=C(0x2f5f8f); g.tubo([R(Vector3(0,1.73,-.004),.09,.111,C(0x244a70)),R(Vector3(0,1.77,-.006),.093,.114,S),R(Vector3(0,1.84,-.012),.07,.085,S),R(Vector3(0,1.87,-.014),.02,.025,S)],10); capelli(C(0xd9d2c6),1.6,.075,false)
# ---- armi: impugnatura in (0,.085,0) lungo z ----
static func arma(s:Skeleton3D,t:String)->Dictionary:
	var at:=BoneAttachment3D.new(); at.bone_name="hand_r"; s.add_child(at); at.name="Mano"; var mi:=MeshInstance3D.new(); at.add_child(mi); var a:={nodo=at,mi=mi}; cambia(a,t); return a
static func cambia(a:Dictionary,t:String):
	if not lame.has(t): lame[t]=lama(t)
	var o=lame[t]; a.mi.mesh=o.mesh; a.mat=o.mat; a.base=Vector3(0,.085,o.base); a.punta=Vector3(0,.085,o.punta)
static func lama(t:String)->Dictionary:
	var g:=Geo.new(false,5); g.varia=.03; g.fine=true; var Z:=func(z,a,b,k,y=0.0): return [Vector3(0,.085+y,z),Vector3(a,0,0),Vector3(0,b,0),k]
	var mat:=StandardMaterial3D.new(); mat.vertex_color_use_as_albedo=true; mat.roughness=.8; var pun:=1.25; var base:=.1; var P:=func(x,y,z,rx=0.0,ry=0.0,rz=0.0): return Transform3D(Basis.from_euler(Vector3(rx,ry,rz)),Vector3(x,.085+y,z))
	var ax:=func(z0,z1,r,k): g.tubo([Z.call(z0,r,r,k),Z.call((z0+z1)/2,r*1.08,r*1.08,k),Z.call(z1,r*.95,r*.95,k)],7,true,true,.05)
	var filo:=func(L): g.tubo(L,4,true,true,0,0)
	var anello:=func(tr:Transform3D,ra:float,r:float,n:int,k:Color,arco:=TAU):
		var Q:=[]
		for i in n+1: var a:=arco*i/n; var d:=tr.basis*Vector3(cos(a),sin(a),0); Q.append([tr*Vector3(cos(a)*ra,sin(a)*ra,0),d*r,tr.basis.z*r,k])
		g.tubo(Q,5,arco<TAU,arco<TAU)
	var A:=C(0xcfd6da); var O:=C(0xe0b25c); var N:=C(0x3a2220); var Le:=C(0x6d5638)
	match t:
		"brigante","normanna","paladino":
			g.tubo([Z.call(-.1,.014,.014,N),Z.call(.085,.013,.015,N)],6); g.sasso(P.call(0,0,-.115).scaled_local(Vector3(.024,.03,.024)),C(0xcf9c46),1,0)
			filo.call([Z.call(.085,.012,.115,C(0xcf9c46)),Z.call(.098,.016,.12,O),Z.call(.112,.012,.112,C(0xcf9c46))]); filo.call([Z.call(.11,.008,.034,A),Z.call(.8,.0065,.028,A),Z.call(1.12,.005,.022,A),Z.call(1.25,.0005,.001,A)]); mat.metallic=.85; mat.roughness=.28
		"saracena":
			pun=1.1; g.tubo([Z.call(-.1,.013,.017,N,-.02),Z.call(.075,.013,.014,N)],6); g.sasso(P.call(0,-.025,-.11).scaled_local(Vector3(.02,.026,.02)),O,1,0); filo.call([Z.call(.075,.01,.075,O),Z.call(.09,.014,.085,O),Z.call(.1,.01,.075,O)])
			var L:=[]; for i in 9: var u:=i/8.0; L.append(Z.call(.1+u*.98,.0075*(1-u*.6),(.026+.02*sin(u*2.3))*(1-pow(u,7)*.97),A,-.03*sin(u*PI)+.15*u*u*u)); filo.call(L)
			mat.metallic=.85; mat.roughness=.25; g.varia=.02
		"murgia":
			pun=1.65; g.tubo([Z.call(-.24,.018,.018,N),Z.call(.13,.018,.02,N)],7); g.sasso(P.call(0,0,-.26).scaled_local(Vector3.ONE*.038),C(0x9a8f86),1,0); filo.call([Z.call(.13,.018,.17,C(0x9a8f86)),Z.call(.155,.024,.18,C(0xb0a59b)),Z.call(.18,.018,.165,C(0x9a8f86))])
			filo.call([Z.call(.18,.013,.055,C(0xb8bcbd)),Z.call(.3,.012,.08,C(0xb8bcbd)),Z.call(1.35,.01,.066,C(0xb8bcbd)),Z.call(1.65,.001,.004,C(0xcfd6da))]); for z in [.45,.8,1.1]: g.scatola(P.call(.0,.0,z),Vector3(.028,.02,.1),C(0x6c7274),{},1.0); mat.metallic=.75; mat.roughness=.42
		"contadino":
			pun=.98; base=.45; ax.call(-.12,.55,.017,Le); var L:=[]; for i in 10: var u:=i/9.0; var a:=lerpf(-.35,2.35,u); L.append([Vector3(0,.085+.30*(1-cos(a))-.02,.55+.33*sin(a)*1.15),Vector3(.006*(1-u*.7),0,0),Vector3(0,cos(a)*.0,0)+Vector3(0,-sin(a+1.57),cos(a+1.57)).normalized()*.035*(1-pow(u,3)*.95),C(0x9a9088)]); g.tubo(L,4,true,true,0,0); mat.metallic=.4; mat.roughness=.55
		"pescatore","fiocina":
			pun=1.55; base=.9; ax.call(-.6,1.2,.017,Le); filo.call([Z.call(1.19,.012,.12,C(0x8f8a86)),Z.call(1.225,.012,.12,C(0x8f8a86))])
			for e in [-1,0,1]: g.tubo([[Vector3(0,.085+e*.105,1.22),Vector3(.009,0,0),Vector3(0,.009,0),C(0xb9b4ae)],[Vector3(0,.085+e*.115,1.42),Vector3(.009,0,0),Vector3(0,.016,0),C(0xb9b4ae)],[Vector3(0,.085+e*.112,1.57),Vector3(.001,0,0),Vector3(0,.001,0),C(0xb9b4ae)]],4)
			for i in 4: anello.call(P.call(0,0,.7+i*.02),.022,.006,7,C(0xc9b98f)); mat.metallic=.3; mat.roughness=.5
		"galeotto","ceppo":
			pun=1.35; base=.6; var M:=C(0x46423e); ax.call(-.15,.4,.022,Le); for i in 7: anello.call(P.call(0,0,.44+i*.075,0,PI/2,PI/2*(i%2)),.04,.011,7,M); g.sasso(P.call(0,0,1.12).scaled_local(Vector3.ONE*.17),C(0x3a3d40),1,.05,2)
			for i in 10: var d:=Vector3(sin(i*2.4)*sqrt(1-pow(1-i*.2,2)),1-i*.2,cos(i*2.4)*sqrt(1-pow(1-i*.2,2))).normalized(); var u:=d.cross(Vector3(.3,.5,.8)).normalized(); var o:=Vector3(0,.085,1.12)+d*.15; g.tubo([[o,u*.03,d.cross(u)*.03,C(0x6a6e72)],[o+d*.1,u*.002,d.cross(u)*.002,C(0x8a8e92)]],5)
			mat.metallic=.6; mat.roughness=.45
		"frate":
			pun=1.45; base=.9; ax.call(-.7,1.1,.02,Le); g.tubo([Z.call(1.08,.03,.03,O),Z.call(1.14,.07,.07,O),Z.call(1.16,.075,.075,O)],8); g.tubo([Z.call(1.16,.035,.035,C(0xe9dfc6)),Z.call(1.38,.033,.033,C(0xf4ecd8))],8); g.scatola(P.call(0,0,.95),Vector3(.02,.26,.04),O); g.tubo([Z.call(1.38,.012,.012,C(0x9fe6ff)),Z.call(1.44,.025,.025,C(0xa8ecff)),Z.call(1.54,.001,.001,C(0xe8fbff))],6)
		"schermidore","coltello":
			pun=.85; g.tubo([Z.call(-.08,.014,.014,N),Z.call(.07,.013,.015,N)],6); filo.call([Z.call(.07,.012,.045,O),Z.call(.085,.012,.045,O)]); filo.call([Z.call(.085,.007,.03,A),Z.call(.5,.007,.036,A,.01),Z.call(.72,.005,.024,A,.02),Z.call(.85,.0005,.001,A,.045)]); mat.metallic=.85; mat.roughness=.25
		"fantoccio":
			pun=1.8; base=1.0; ax.call(-.75,1.35,.019,C(0x6a4a35)); filo.call([Z.call(1.34,.02,.04,O),Z.call(1.38,.008,.105,C(0xd8d2c8)),Z.call(1.55,.007,.06,C(0xd8d2c8)),Z.call(1.8,.0005,.001,C(0xd8d2c8))]); g.tubo([[Vector3(0,.0,1.36),Vector3(.007,0,0),Vector3(0,0,.05),O],[Vector3(0,-.14,1.45),Vector3(.004,0,0),Vector3(0,0,.012),O]],4); g.scatola(P.call(.02,-.12,1.22),Vector3(.008,.25,.12),C(0xb3261e)); mat.metallic=.5; mat.roughness=.45
		"bandista":
			pun=1.2; base=.6; ax.call(-.2,.9,.026,C(0x5a3d2a)); g.sasso(P.call(0,0,1.02).scaled_local(Vector3(.17,.17,.19)),C(0xe8d8bd),1,.04,2); g.tubo([Z.call(.99,.178,.178,C(0x8a2f22)),Z.call(1.05,.178,.178,C(0x8a2f22))],12)
		"musiva":
			pun=1.4; base=.8; ax.call(-.5,1.25,.02,C(0x6b4a2c)); filo.call([[Vector3(0,.085,1.0),Vector3(.014,0,0),Vector3(0,0,.12),C(0x2c2a30)],[Vector3(0,.25,1.02),Vector3(.009,0,0),Vector3(0,0,.17),C(0x2c2a30)],[Vector3(0,.33,1.02),Vector3(.002,0,0),Vector3(0,0,.21),C(0xe6d9ba)]]); filo.call([[Vector3(0,.07,1.0),Vector3(.012,0,0),Vector3(0,0,.05),C(0xc98a34)],[Vector3(0,-.1,1.03),Vector3(.002,0,0),Vector3(0,0,.01),C(0xc98a34)]])
		"elefante":
			pun=1.4; base=.8; ax.call(-.35,.95,.036,C(0x6b4a2c)); g.scatola(P.call(0,0,1.12),Vector3(.28,.28,.42),C(0x8f2f1f)); for z in [.94,1.3]: g.scatola(P.call(0,0,z),Vector3(.31,.31,.07),C(0xc98a34)); g.varia=.15; for i in 14: g.scatola(P.call((.145 if i%2 else -.145),((i>>1)%3-1)*.09,1.04+(i%4)*.055),Vector3(.02,.05,.045),C([0xe6d9ba,0x2c2a30,0x5f7350][i%3]))
		"sirena":
			pun=1.45; base=.5; var M:=C(0x8a8f90); for i in 14: anello.call(P.call(0,-.01*sin(i*.4),.0+i*.085,0,PI/2,PI/2*(i%2)),.048,.012,7,M); anello.call(P.call(0,.06,1.27,0,PI/2,-1.2),.11,.022,9,C(0xb7bcbd),PI*1.35); mat.metallic=.6; mat.roughness=.4
		"dama":
			pun=1.95; base=1.0; ax.call(-.6,1.25,.026,C(0x5b4030)); g.sasso(P.call(0,0,-.62).scaled_local(Vector3.ONE*.05),O,1,0); var G:=C(0xe6b13e) # il vitello d'oro in cima
			g.tubo([Z.call(1.24,.05,.05,O),Z.call(1.3,.075,.075,O),Z.call(1.33,.075,.075,O)],8); g.tubo([[Vector3(0,.22,1.36),Vector3(.02,0,0),Vector3(0,.06,0),G],[Vector3(0,.22,1.4),Vector3(.095,0,0),Vector3(0,.115,0),G],[Vector3(0,.215,1.62),Vector3(.09,0,0),Vector3(0,.1,0),G],[Vector3(0,.23,1.8),Vector3(.095,0,0),Vector3(0,.125,0),G],[Vector3(0,.29,1.88),Vector3(.055,0,0),Vector3(0,.08,0),G]],9)
			g.tubo([[Vector3(0,.3,1.82),Vector3(.055,0,0),Vector3(0,.075,0),G],[Vector3(0,.38,1.93),Vector3(.06,0,0),Vector3(0,.075,0),G],[Vector3(0,.35,2.06),Vector3(.035,0,0),Vector3(0,.04,0),C(0xb87f22)]],8)
			for e in [-1,1]:
				for z in [1.42,1.79]: g.tubo([[Vector3(e*.055,.15,z),Vector3(.026,0,0),Vector3(0,0,.03),G],[Vector3(e*.055,.05,z),Vector3(.02,0,0),Vector3(0,0,.022),G]].map(func(q): return [q[0],q[2],q[1],q[3]]),5)
				g.tubo([[Vector3(e*.04,.44,1.92),Vector3(.016,0,0),Vector3(0,0,.016),C(0xf7e7b0)],[Vector3(e*.12,.52,1.95),Vector3(.002,0,0),Vector3(0,0,.002),C(0xf7e7b0)]].map(func(q): return [q[0],q[2],q[1],q[3]]),5); g.scatola(P.call(e*.09,.31,1.88),Vector3(.07,.03,.035),G)
			mat.metallic=.8; mat.roughness=.3
		"cavaliere":
			pun=1.95; base=.3; var S:=C(0xd4cec6); g.tubo([Z.call(-.26,.022,.022,N),Z.call(.13,.02,.022,N)],7); g.sasso(P.call(0,0,-.29).scaled_local(Vector3.ONE*.05),O,1,0); filo.call([Z.call(.13,.025,.24,O),Z.call(.17,.03,.25,O),Z.call(.21,.025,.22,O)]); filo.call([Z.call(.2,.018,.085,S),Z.call(1.55,.015,.085,S),Z.call(1.95,.001,.003,S)]); for i in 6: anello.call(P.call(0,0,.42+i*.2,0,PI/2),.035,.012,8,C(0x8b817a)); mat.metallic=.35; mat.roughness=.5
		"pellegrino":
			pun=1.45; base=.8; ax.call(-.75,1.3,.018,Le); g.sasso(P.call(0,0,1.33).scaled_local(Vector3.ONE*.05),C(0x5a4630),1,.05); g.sasso(P.call(0,0,1.12).scaled_local(Vector3.ONE*.034),C(0x5a4630),1,.05); g.sasso(P.call(.03,-.08,1.0).scaled_local(Vector3(.05,.075,.05)),C(0xb98a4a),1,.05); g.sasso(P.call(.03,-.17,1.0).scaled_local(Vector3(.065,.07,.065)),C(0xb98a4a),1,.05)
		"longobardo":
			pun=1.2; base=.7; ax.call(-.25,1.15,.021,Le); filo.call([[Vector3(0,.09,1.0),Vector3(.018,0,0),Vector3(0,0,.07),C(0x8e9496)],[Vector3(0,.24,1.02),Vector3(.01,0,0),Vector3(0,0,.13),C(0xb8bfc2)],[Vector3(0,.33,1.0),Vector3(.001,0,0),Vector3(0,0,.2),C(0xdfe5e7)]]); g.scatola(P.call(0,-.03,1.0),Vector3(.05,.06,.1),C(0x8e9496)); for z in [.1,.24,.38]: g.tubo([Z.call(z,.026,.026,O),Z.call(z+.03,.026,.026,O)],6)
			mat.metallic=.55; mat.roughness=.4
		"berta": # lancia corta, con una penna legata sotto il ferro
			pun=1.5; base=.8; ax.call(-.55,1.2,.017,Le); filo.call([Z.call(1.15,.018,.03,O),Z.call(1.25,.012,.065,O),Z.call(1.5,.001,.002,O)]); for i in 3: g.scatola(P.call(.0,-.1-.05*i,1.05+i*.03,.5),Vector3(.008,.16,.035),C(0xe4e1d8)); mat.metallic=.4; mat.roughness=.45
		"decollato": # la mannaia che l'ha fatto
			pun=1.25; base=.65; ax.call(-.2,1.1,.022,Le); filo.call([[Vector3(0,.1,.95),Vector3(.016,0,0),Vector3(0,0,.16),C(0x5a5654)],[Vector3(0,.32,.97),Vector3(.01,0,0),Vector3(0,0,.22),C(0x7a7674)],[Vector3(0,.44,.97),Vector3(.001,0,0),Vector3(0,0,.25),C(0x9a4a3a)]]); mat.metallic=.5; mat.roughness=.5
		"carceriere": # catena con un mazzo di chiavi grande come una testa
			pun=1.75; base=.7; var M:=C(0x5a5650); ax.call(-.12,.16,.024,Le); for i in 12: anello.call(P.call(0,-.01*sin(i*.5),.2+i*.085,0,PI/2,PI/2*(i%2)),.05,.014,7,M)
			anello.call(P.call(0,0,1.36,0,PI/2),.17,.022,12,C(0x9a7a3a)); for i in 6: var u:=(i-2.5)*.42; var q:=P.call(0,0,1.36,u) as Transform3D; g.scatola(q*Transform3D(Basis(),Vector3(.03*(1 if i%2 else -1),0,.3)),Vector3(.03,.04,.26),M); g.scatola(q*Transform3D(Basis(),Vector3(.03*(1 if i%2 else -1),.05,.4)),Vector3(.022,.09,.06),M)
			mat.metallic=.6; mat.roughness=.45
		"dragut": # scimitarra larga, col filo d'oro
			pun=1.32; g.tubo([Z.call(-.11,.014,.018,N,-.02),Z.call(.075,.014,.015,N)],6); g.sasso(P.call(0,-.03,-.13).scaled_local(Vector3(.024,.032,.026)),O,1,0); filo.call([Z.call(.075,.012,.09,O),Z.call(.095,.016,.1,O),Z.call(.11,.012,.08,O)])
			var L:=[]; for i in 10: var u:=i/9.0; L.append(Z.call(.11+u*1.2,.008*(1-u*.6),(.032+.045*sin(u*2.5))*(1-pow(u,8)*.97),A,-.03*sin(u*PI)+.2*u*u*u))
			filo.call(L); mat.metallic=.8; mat.roughness=.25
		"rotari":
			pun=1.75; base=.95; g.varia=.08; ax.call(-.5,1.6,.03,C(0x4a3426))
			for e in [-1,1]: filo.call([[Vector3(0,.085+e*.02,1.34),Vector3(.024,0,0),Vector3(0,0,.09),C(0x3a3634)],[Vector3(0,.085+e*.2,1.36),Vector3(.014,0,0),Vector3(0,0,.17),C(0x5a5650)],[Vector3(0,.085+e*.32,1.36),Vector3(.001,0,0),Vector3(0,0,.27),C(0xfff6de)]])
			g.sasso(P.call(0,0,1.64).scaled_local(Vector3.ONE*.06),C(0xc9a04a),1,.05); mat.roughness=.85
		"orco": # un ulivo giovane, con le radici in cima
			pun=1.8; base=.7; g.varia=.1; g.tubo([Z.call(-.3,.035,.035,C(0x5a4632)),Z.call(.4,.05,.05,C(0x6a5640)),Z.call(1.1,.09,.085,C(0x5a4632)),Z.call(1.55,.15,.14,C(0x6a5640)),Z.call(1.75,.1,.1,C(0x4a3826))],8,true,true,.12)
			for i in 9: var a:=i*2.4; var d:=Vector3(cos(a),sin(a),.35*(i%3)-.1).normalized(); var o:=Vector3(0,.085,1.42+.04*(i%4)); g.tubo([[o,d.cross(Vector3.BACK)*.045,Vector3.BACK*.045,C(0x5a4632)],[o+d*.3,d.cross(Vector3.BACK)*.006,Vector3.BACK*.006,C(0x3a2a1e)]],5)
		"calcante": # il bastone ricurvo degli indovini
			pun=1.62; base=.7; ax.call(-.7,1.35,.021,C(0x6a4a2c)); var L_:=[]; for i in 10: var a:=i*.62; var r:=.15-.011*i; L_.append([Vector3(0,.085+.15-cos(a)*r,1.35+sin(a)*r),Vector3(.022-.0012*i,0,0),Vector3(0,cos(a+PI/2),-sin(a+PI/2))*(.022-.0012*i),C(0xc99a45) if i%3==0 else C(0x6a4a2c)]); g.tubo(L_,6)
		"serpe": # l'asta della lanterna, col vetro ancora unto
			pun=1.6; base=.8; ax.call(-.6,1.1,.02,C(0x3a3130)); filo.call([Z.call(1.08,.02,.03,O),Z.call(1.2,.014,.06,O),Z.call(1.6,.001,.002,O)]); anello.call(P.call(0,-.1,1.05,0,PI/2),.05,.008,8,O)
			g.tubo([[Vector3(0,-.07,1.05),Vector3(.03,0,0),Vector3(0,0,.03),O],[Vector3(0,-.11,1.05),Vector3(.075,0,0),Vector3(0,0,.075),O],[Vector3(0,-.12,1.05),Vector3(.06,0,0),Vector3(0,0,.06),Color(3.4,2.2,.6)],[Vector3(0,-.28,1.05),Vector3(.06,0,0),Vector3(0,0,.06),Color(3.4,2.2,.6)],[Vector3(0,-.3,1.05),Vector3(.075,0,0),Vector3(0,0,.075),O]],6)
			mat.metallic=.4; mat.roughness=.4
		"uriano": # lancia corta, la punta a foglia di bronzo verde
			pun=1.75; base=.9; ax.call(-.7,1.35,.02,C(0x5a4a38)); filo.call([Z.call(1.3,.026,.03,C(0x8a7a44)),Z.call(1.42,.014,.07,C(0x7fa08a)),Z.call(1.6,.01,.045,C(0x9ab8a0)),Z.call(1.78,.001,.002,C(0xd0e0c8))]); g.tubo([Z.call(1.2,.03,.03,C(0x6a2f26)),Z.call(1.3,.03,.03,C(0x6a2f26))],6); mat.metallic=.4; mat.roughness=.5
		"stele": # il ciglio di un'altra lastra
			pun=1.35; base=.5; g.scatola(P.call(0,0,.5),Vector3(.13,.16,1.5),C(0xbdb397)); g.scatola(P.call(0,0,1.12),Vector3(.2,.34,.42),C(0xd2c9ae)); for i in 3: g.scatola(P.call(.104,0,1.0+i*.12,.6),Vector3(.01,.2,.02),C(0x6f4a3c))
		"prelato": # il pastorale, col ricciolo
			pun=1.75; base=.8; ax.call(-.8,1.35,.02,C(0xb89a44)); var L_:=[]; for i in 12: var a:=i*.6; var r:=.17-.0115*i; L_.append([Vector3(0,.085+.17-cos(a)*r,1.35+sin(a)*r),Vector3(.022-.001*i,0,0),Vector3(0,cos(a+PI/2),-sin(a+PI/2))*(.022-.001*i),C(0xd9ba5a)]); g.tubo(L_,6)
			mat.metallic=.5; mat.roughness=.4
		"tauro": # la bipenne: due lune di bronzo
			pun=1.8; base=.9; ax.call(-.8,1.7,.034,C(0x3a2c26)); var O_:=C(0xb08a3a)
			for e in [-1,1]: filo.call([[Vector3(0,.085+e*.03,1.4),Vector3(.03,0,0),Vector3(0,0,.07),O_],[Vector3(0,.085+e*.2,1.4),Vector3(.02,0,0),Vector3(0,0,.13),C(0x6f9a80)],[Vector3(0,.085+e*.38,1.4),Vector3(.012,0,0),Vector3(0,0,.3),C(0x8fb89a)],[Vector3(0,.085+e*.46,1.4),Vector3(.001,0,0),Vector3(0,0,.36),C(0xe4f0d0)]])
			g.tubo([Z.call(1.28,.05,.05,O_),Z.call(1.52,.05,.05,O_)],7); g.cono(P.call(0,0,1.7,PI/2),.035,0,.2,O_,6); mat.metallic=.55; mat.roughness=.45
		"pescecane": # l'ancora che gli era rimasta in gola
			pun=1.5; base=.7; var Fe_:=C(0x3a4448); ax.call(-.4,1.35,.035,Fe_); anello.call(P.call(0,0,-.47,0,PI/2),.08,.02,9,Fe_); g.tubo([[Vector3(-.28,.085,-.25),Vector3(0,.025,0),Vector3(0,0,.025),C(0x5a4030)],[Vector3(.28,.085,-.25),Vector3(0,.025,0),Vector3(0,0,.025),C(0x5a4030)]],6)
			for s in [-1,1]: g.tubo([[Vector3(0,.085,1.38),Vector3(.035,0,0),Vector3(0,0,.045),Fe_],[Vector3(0,.085+s*.24,1.3),Vector3(.03,0,0),Vector3(0,.02,.03),Fe_],[Vector3(0,.085+s*.4,1.08),Vector3(.045,0,0),Vector3(0,.03,.03),C(0x5a666a)],[Vector3(0,.085+s*.46,.92),Vector3(.003,0,0),Vector3(0,.003,.003),C(0x8a969a)]],6)
			mat.metallic=.6; mat.roughness=.6
		"almissa": # sciabola corta da abbordaggio
			pun=1.05; g.tubo([Z.call(-.09,.014,.016,N),Z.call(.07,.014,.014,N)],6); g.sasso(P.call(0,.05,.0).scaled_local(Vector3(.02,.07,.09)),C(0x6a6660),1,0); var L:=[]; for i in 8: var u:=i/7.0; L.append(Z.call(.08+u*.96,.009*(1-u*.6),(.04+.022*sin(u*2.6))*(1-pow(u,9)*.97),C(0xb0b4b4),.1*u*u))
			filo.call(L); mat.metallic=.75; mat.roughness=.4
		"cavalletta": # la falce messoria
			pun=1.15; ax.call(-.35,.62,.018,Le); filo.call([[Vector3(0,.1,.58),Vector3(.014,0,0),Vector3(0,0,.05),C(0x6a6a62)],[Vector3(0,.24,.78),Vector3(.009,0,0),Vector3(0,.03,.045),C(0xa8aca8)],[Vector3(0,.26,1.0),Vector3(.006,0,0),Vector3(0,.035,.02),C(0xc8ccc8)],[Vector3(0,.14,1.15),Vector3(.001,0,0),Vector3(0,.004,.002),C(0xe0e4e0)]])
		"locusta": # una sua zampa, seghettata
			pun=1.7; base=.7; var V:=C(0x8a963e); g.tubo([Z.call(-.35,.02,.02,V),Z.call(.3,.035,.05,V),Z.call(.8,.028,.04,C(0x6a7430)),Z.call(1.35,.014,.024,V),Z.call(1.7,.001,.002,C(0xe0c870))],6)
			for i in 9: g.cono(P.call(0,.03,.42+i*.12,2.4),.014,.0,.12-.006*i,C(0xe0c870),4)
		"masnadiero": # lo schioppo, a tromba
			pun=1.15; base=.4; g.scatola(P.call(0,-.05,-.2,.25),Vector3(.045,.13,.34),Le); g.tubo([Z.call(-.02,.028,.034,Le),Z.call(.55,.022,.026,Le)],6); g.tubo([Z.call(.0,.024,.024,C(0x4a4a4e),.035),Z.call(.95,.02,.02,C(0x4a4a4e),.035),Z.call(1.15,.05,.05,O,.035),Z.call(1.16,.034,.034,C(0x0a0808),.035)],8); g.scatola(P.call(.02,.06,.04),Vector3(.02,.05,.07),O)
		"carbonaio": # il palo per rompere la carbonaia, col ferro ancora rosso
			pun=1.9; base=.9; ax.call(-.7,1.6,.032,C(0x2a201a)); g.scatola(P.call(0,.02,1.62),Vector3(.09,.12,.14),C(0x2a2626)); filo.call([[Vector3(0,.02,1.62),Vector3(.026,0,0),Vector3(0,0,.13),C(0x3a3030)],[Vector3(0,.3,1.64),Vector3(.016,0,0),Vector3(0,0,.2),Color(2.4,.7,.16)],[Vector3(0,.4,1.62),Vector3(.002,0,0),Vector3(0,0,.26),Color(4.4,1.8,.4)]]); g.cono(P.call(0,-.12,1.62,-PI/2),.05,.0,.24,C(0x3a3030),5)
		"diomede","lancia": # la lancia che feri' due dei
			pun=2.35; base=1.2; ax.call(-1.0,1.8,.024,C(0x6b4426)); g.tubo([Z.call(-1.12,.004,.004,O),Z.call(-.95,.03,.03,O)],6); g.tubo([Z.call(1.68,.034,.034,O),Z.call(1.82,.026,.026,O)],7); filo.call([Z.call(1.8,.02,.04,O),Z.call(1.92,.018,.1,C(0xf0d890)),Z.call(2.1,.012,.065,C(0xf0d890)),Z.call(2.35,.001,.002,C(0xfff0c0))])
			for z in [-.1,.45]: g.tubo([Z.call(z,.03,.03,C(0x8a2018)),Z.call(z+.16,.03,.03,C(0x8a2018))],6)
			mat.metallic=.6; mat.roughness=.35; mat.emission_enabled=true; mat.emission=Color(.18,.09,.02)
		"gargano": # il pungolo dei buoi, col ferro e i sonagli
			pun=2.05; base=1.0; ax.call(-.85,1.65,.026,C(0x5a3a22)); filo.call([Z.call(1.62,.03,.06,O),Z.call(1.7,.016,.085,A),Z.call(1.85,.012,.05,A),Z.call(2.05,.001,.002,A)]); filo.call([[Vector3(0,.05,1.6),Vector3(.02,0,0),Vector3(0,0,.03),A],[Vector3(0,-.14,1.72),Vector3(.012,0,0),Vector3(0,0,.02),A],[Vector3(0,-.12,1.86),Vector3(.001,0,0),Vector3(0,0,.002),A]])
			for z in [1.42,1.5]: anello.call(P.call(0,-.05,z,0,PI/2),.045,.01,8,O)
			for z in [.0,.5]: g.tubo([Z.call(z,.032,.032,O),Z.call(z+.05,.032,.032,O)],7)
			mat.metallic=.4; mat.roughness=.5
		"michele":
			pun=1.4; g.tubo([Z.call(-.13,.014,.015,C(0xe9e4da)),Z.call(.08,.014,.015,C(0xe9e4da))],6); g.sasso(P.call(0,0,-.15).scaled_local(Vector3.ONE*.034),O,1,0); filo.call([Z.call(.08,.014,.15,O),Z.call(.1,.02,.16,O),Z.call(.125,.012,.13,O)])
			var L:=[]; for i in 13: var u:=i/12.0; L.append(Z.call(.12+u*1.28,.009*(1-u*.7),(.036+.009*sin(u*20))*(1-pow(u,5)*.97),C([0xf6e2a0,0xfff3d0][i%2]),.02*sin(u*20))) # la lama ondeggia come una fiamma
			filo.call(L); mat.metallic=.6; mat.roughness=.25; mat.emission_enabled=true; mat.emission=Color(.5,.32,.08)
		"tarantata","falce":
			pun=1.45; g.tubo([Z.call(-.1,.013,.015,N),Z.call(.08,.013,.014,N)],6); filo.call([Z.call(.08,.012,.08,O),Z.call(.1,.012,.08,O)]); var L:=[]; for i in 11: var u:=i/10.0; L.append(Z.call(.1+u*1.32,.007*(1-u*.7),.034*(1-pow(u,3)*.97),C(0xd9dde0),.26*u*u)); filo.call(L); mat.metallic=.85; mat.roughness=.22
		"leucasia":
			pun=1.75; base=.9; var Br:=C(0xc08a3a); anello.call(P.call(0,0,-.55,0,PI/2),.09,.026,10,C(0x8a5a22)); g.tubo([Z.call(-.46,.03,.03,Br),Z.call(.6,.036,.036,Br),Z.call(1.15,.05,.05,Br),Z.call(1.25,.12,.12,Br),Z.call(1.42,.18,.18,Br),Z.call(1.56,.16,.16,Br),Z.call(1.66,.08,.08,C(0x8a5a22)),Z.call(1.78,.05,.05,C(0x8a5a22))],10); mat.metallic=.8; mat.roughness=.32
		"pietra","pizzomunno":
			var l:=C(0x7d5f3d); var bo:=t=="pizzomunno"; pun=1.95 if bo else 1.7; base=.5; g.varia=.1; g.tubo([Z.call(-.55,.016,.016,l),Z.call(.2,.021,.021,l),Z.call(1.05,.02,.02,l),Z.call(1.2,.018,.06,l),Z.call(1.4,.014,.105,l),Z.call(pun-.05,.012,.11,l),Z.call(pun,.008,.085,l)],6,true,true,.04)
			for z in [.0,.35,1.1]: g.tubo([Z.call(z,.026,.026,C(0x4d5a5c)),Z.call(z+.05,.026,.026,C(0x4d5a5c))],6)
			for i in 9: g.sasso(P.call(.015*(1 if i%2 else -1),g.rng.randf_range(-.08,.08),g.rng.randf_range(1.2,pun-.05)).scaled_local(Vector3.ONE*g.rng.randf_range(.012,.022)),C(0xe8e2d2),0,.2,i)
	g.fine=false # legatura dell'impugnatura, ghiere sulle aste, sguscio delle lame dritte
	var asta:=t in ["contadino","pescatore","fiocina","galeotto","ceppo","frate","fantoccio","bandista","musiva","elefante","dama","pellegrino","longobardo","berta","decollato","lancia"]
	var corta:=t in ["brigante","normanna","paladino","saracena","murgia","schermidore","coltello","cavaliere","dragut"]
	if corta: var z0:=-.22 if t in ["murgia","cavaliere"] else -.085; var zf:=.11 if t in ["murgia","cavaliere"] else .06; var m:=int((zf-z0)/.016); var rg:=.0215 if t in ["murgia","cavaliere"] else .0162; for i in m: g.tubo([Z.call(z0+i*.016,rg,rg*1.05,N.lightened(.09) if i%2 else N.darkened(.25),-.01 if t in ["saracena","dragut"] else 0.0),Z.call(z0+i*.016+.011,rg,rg*1.05,N.lightened(.09) if i%2 else N.darkened(.25),-.01 if t in ["saracena","dragut"] else 0.0)],7)
	if asta: var ra:=.04 if t=="elefante" else .03 if t in ["bandista","dama"] else .0245; for i in 9: g.tubo([Z.call(-.07+i*.018,ra,ra,N.lightened(.1) if i%2 else N),Z.call(-.057+i*.018,ra,ra,N.lightened(.1) if i%2 else N)],8)
	var sg:Array={brigante=[.15,.95],normanna=[.15,.95],paladino=[.15,.95],schermidore=[.13,.5],cavaliere=[.3,1.5]}.get(t,[]); if sg.size(): for e in [-1,1]: g.scatola(P.call(e*(.0165 if t=="cavaliere" else .0068),0,(sg[0]+sg[1])/2),Vector3(.0025,.011 if t!="cavaliere" else .03,sg[1]-sg[0]),C(0x7d868c))
	return {mesh=g.mesh(mat),mat=mat,base=base,punta=pun}
