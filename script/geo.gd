class_name Geo
# Costruisce mesh low poly a facce piatte, con colori per vertice e (se servono) ossa
var v:=PackedVector3Array(); var n:=PackedVector3Array(); var c:=PackedColorArray()
var os:=PackedInt32Array(); var ps:=PackedFloat32Array(); var pelle:=false; var varia:=.05
var rng:=RandomNumberGenerator.new(); var fine:=false # fine = corpi piu' tondi: anelli di mezzo e piu' lati nei tubi
func _init(con_ossa:=false,seme:=1): pelle=con_ossa; rng.seed=seme
static func col(h:int)->Color: return Color.hex((h<<8)|255).srgb_to_linear()
func tri(a:Vector3,b:Vector3,d:Vector3,k:Color,p:=[]):
	var m:=(d-a).cross(b-a)
	if m.length_squared()<1e-12: return
	m=m.normalized(); var f:=1.0+rng.randf_range(-varia,varia); var q:=Color(k.r*f,k.g*f,k.b*f,k.a)
	for i in 3:
		v.append([a,b,d][i]); n.append(m); c.append(q)
		if pelle:
			var w:Dictionary=p[i] if p else {0:1.0}
			var ks:=w.keys(); var tot:=0.0
			for j in ks: tot+=w[j]
			for j in 4:
				os.append(ks[j] if j<ks.size() else 0); ps.append(w[ks[j]]/tot if j<ks.size() else 0.0)
# anelli: [centro, asse U, asse V, colore, pesi]; il verso e' U x V = avanti lungo il tubo
func tubo(r:Array,lati:=8,chiudi_a:=true,chiudi_b:=true,irr:=0.0,quadro:=0.0,giro:=0.0):
	if fine and lati>=6 and quadro==0.0:
		lati=int(ceil(lati*1.5)); if r.size()>=3: r=_infitti(r)
	var P:=[]
	for a in r:
		var q:=[]
		for i in lati:
			var t:=TAU*(i+giro)/lati; var x:=cos(t); var y:=sin(t)
			if quadro>0: # verso il quadrato
				var m:=maxf(absf(x),absf(y)); x=lerpf(x,x/m,quadro); y=lerpf(y,y/m,quadro)
			var g:=1.0+(rng.randf_range(-irr,irr) if irr>0 else 0.0)
			q.append(a[0]+(a[1]*x+a[2]*y)*g)
		P.append(q)
	for j in r.size()-1:
		var wa=r[j][4] if pelle else null; var wb=r[j+1][4] if pelle else null
		for i in lati:
			var k:=(i+1)%lati
			tri(P[j][i],P[j+1][i],P[j][k],r[j][3],[wa,wb,wa] if pelle else [])
			tri(P[j][k],P[j+1][i],P[j+1][k],r[j][3],[wa,wb,wb] if pelle else [])
	for e in [[chiudi_a,0,true],[chiudi_b,r.size()-1,false]]:
		if not e[0]: continue
		var a=r[e[1]]; var w=a[4] if pelle else null
		for i in lati:
			var k:=(i+1)%lati
			if not e[2]: tri(a[0],P[e[1]][k],P[e[1]][i],a[3],[w,w,w] if pelle else [])
			else: tri(a[0],P[e[1]][i],P[e[1]][k],a[3],[w,w,w] if pelle else [])
# un anello in mezzo a ogni coppia, sulla curva che passa per i vicini
func _infitti(r:Array)->Array:
	var o:=[]
	for j in r.size()-1:
		var a=r[j]; var b=r[j+1]; var p=r[maxi(j-1,0)]; var d=r[mini(j+2,r.size()-1)]; o.append(a); var q:=[]
		for e in 3: q.append(((a[e] as Vector3)+b[e])*.5+((a[e] as Vector3)-p[e]+b[e]-d[e])*.045)
		q.append(a[3])
		if pelle:
			var w:Dictionary=a[4]; var u:Dictionary=b[4]; var t:={}; for k in w: t[k]=float(w[k])
			for k in u: t[k]=t.get(k,0.0)+u[k]
			var ks:=t.keys(); ks.sort_custom(func(x,y): return t[x]>t[y]); var f:={}; for i in mini(4,ks.size()): f[ks[i]]=t[ks[i]]
			q.append(f)
		o.append(q)
	o.append(r[-1]); return o
func scatola(t:Transform3D,s:Vector3,k:Color,w={},rastr:=1.0):
	var h:=s*.5; var r:=[]
	for y in [-1,1]:
		var f:=1.0 if y<0 else rastr
		r.append([t*Vector3(0,h.y*y,0),t.basis.z*h.z*f*1.0,t.basis.x*h.x*f,k,w])
	tubo(r,4,true,true,0,1.0,.5)
func cono(t:Transform3D,ra:float,rb:float,h:float,k:Color,lati:=8,w={}):
	tubo([[t.origin,t.basis.z*ra,t.basis.x*ra,k,w],[t*Vector3(0,h,0),t.basis.z*rb,t.basis.x*rb,k,w]],lati)
# sasso: icosfera deformata
static var ICO:=[]
static func ico()->Array:
	if ICO: return ICO
	var f:=(1+sqrt(5))/2; var p:=[]
	for q in [[-1,f,0],[1,f,0],[-1,-f,0],[1,-f,0],[0,-1,f],[0,1,f],[0,-1,-f],[0,1,-f],[f,0,-1],[f,0,1],[-f,0,-1],[-f,0,1]]: p.append(Vector3(q[0],q[1],q[2]).normalized())
	for q in [[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]]: ICO.append([p[q[0]],p[q[1]],p[q[2]]])
	return ICO
func sasso(t:Transform3D,k:Color,sudd:=1,irr:=.22,seme:=0,w={},taglio:=0.0):
	var F:=ico()
	for s in sudd:
		var G:=[]
		for f in F:
			var a=((f[0]+f[1])/2).normalized(); var b=((f[1]+f[2])/2).normalized(); var d=((f[2]+f[0])/2).normalized()
			G.append_array([[f[0],a,d],[a,f[1],b],[d,b,f[2]],[a,b,d]])
		F=G
	var no:=FastNoiseLite.new(); no.seed=seme; no.frequency=.55
	var D:=func(p:Vector3)->Vector3:
		var q:=p*(1+no.get_noise_3dv(p*1.6)*irr*2.4)
		if taglio>0: q.y=signf(q.y)*minf(absf(q.y),taglio)
		return q
	for f in F: tri(t*(D.call(f[0])),t*(D.call(f[2])),t*(D.call(f[1])),k,[w,w,w] if pelle else [])
func mesh(mat:Material=null,m:ArrayMesh=null)->ArrayMesh:
	if m==null: m=ArrayMesh.new()
	if v.is_empty(): return m
	var a:=[]; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX]=v; a[Mesh.ARRAY_NORMAL]=n; a[Mesh.ARRAY_COLOR]=c
	if pelle:
		a[Mesh.ARRAY_BONES]=os; a[Mesh.ARRAY_WEIGHTS]=ps; var u:=PackedVector2Array(); var u2:=PackedVector2Array() # posizione a riposo, per venature e trama
		for p in v: u.append(Vector2(p.x,p.y)); u2.append(Vector2(p.z,0))
		a[Mesh.ARRAY_TEX_UV]=u; a[Mesh.ARRAY_TEX_UV2]=u2
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); m.surface_set_material(m.get_surface_count()-1,mat); return m
