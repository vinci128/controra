class_name Terreno
# Dove si cammina e a che altezza: griglie ricavate dal mondo, una per zona. dist>0 dentro il percorso.
static var dati:Dictionary; static var zone:={}
static func gioco()->Dictionary:
	if dati.is_empty(): dati=JSON.parse_string(FileAccess.get_file_as_string("res://dati/gioco.json")); Lingua.segna(dati)
	return dati
static func zona_di(z:float)->String: return "segrete" if z<-800 else "peschici" if z<-200 else "terra" if z<400 else "salento" if z<1600 else "vieste" if z<2500 else "monte" if z<2950 else "tremiti" if z<3500 else "calena" if z<4100 else "umbra" if z<5000 else "sogno" if z<5300 else "uria"
static func di(n:String)->Terreno:
	if not zone.has(n): zone[n]=Terreno.new(n)
	return zone[n]
var x0:float; var z0:float; var w:int; var h:int; var p:float; var b:PackedByteArray; var cols:=[]; var chiusi:=0; var celle:={}
func _init(n:String):
	var i=gioco().griglie[n]; x0=i.x0; z0=i.z0; w=int(i.w); h=int(i.h); p=i.passo; b=FileAccess.get_file_as_bytes("res://dati/griglia_%s.bin"%n).decompress_dynamic(-1,FileAccess.COMPRESSION_GZIP)
	for c in gioco().cols:
		if zona_di(c.z)!=n: continue
		for a in range(int(floor((c.x-c.r-1)/4)),int(floor((c.x+c.r+1)/4))+1):
			for e in range(int(floor((c.z-c.r-1)/4)),int(floor((c.z+c.r+1)/4))+1):
				var k:=Vector2i(a,e)
				if not celle.has(k): celle[k]=[]
				celle[k].append(Vector3(c.x,c.z,c.r))
func cancello(i:int,chiuso:bool): chiusi=(chiusi|(1<<i)) if chiuso else (chiusi&~(1<<i))
func _d(i:int,j:int)->float:
	if i<0 or j<0 or i>=w or j>=h: return -8.0
	var o:=(j*w+i)*4; var g:=b[o+1]
	if g and chiusi&(1<<g): return -.6
	return b.decode_s8(o)*.0625
func dist(x:float,z:float)->float:
	var u:=(x-x0)/p; var v:=(z-z0)/p; var i:=int(floor(u)); var j:=int(floor(v)); u-=i; v-=j
	return lerpf(lerpf(_d(i,j),_d(i+1,j),u),lerpf(_d(i,j+1),_d(i+1,j+1),u),v)
func dentro(x:float,z:float)->bool: return dist(x,z)>0.0
func _q(i:int,j:int)->float: return b.decode_s16((clampi(j,0,h-1)*w+clampi(i,0,w-1))*4+2)*.01
func quota(x:float,z:float)->float:
	var u:=(x-x0)/p; var v:=(z-z0)/p; var i:=int(floor(u)); var j:=int(floor(v)); u-=i; v-=j
	return lerpf(lerpf(_q(i,j),_q(i+1,j),u),lerpf(_q(i,j+1),_q(i+1,j+1),u),v)
# scivola lungo i bordi e attorno agli ostacoli tondi
func muovi(o:Vector3,m:Vector3,r:float)->Vector3:
	var n:=maxi(1,ceili(Vector2(m.x,m.z).length()/.15)); var x:=o.x; var z:=o.z; var dx:=m.x/n; var dz:=m.z/n
	for s in n:
		var nx:=x+dx; var nz:=z+dz
		var L=celle.get(Vector2i(int(floor(nx/4)),int(floor(nz/4))))
		if L:
			for c in L:
				var ex:float=nx-c.x; var ez:float=nz-c.y; var q:=sqrt(ex*ex+ez*ez); var mn:float=c.z+r
				if q<mn and q>.001: nx=c.x+ex/q*mn; nz=c.y+ez/q*mn
		var d:=dist(nx,nz)
		if d<.06:
			for k in 3:
				var gx:=dist(nx+.15,nz)-dist(nx-.15,nz); var gz:=dist(nx,nz+.15)-dist(nx,nz-.15); var l:=sqrt(gx*gx+gz*gz)
				if l<.001: break
				nx+=gx/l*(.07-d); nz+=gz/l*(.07-d); d=dist(nx,nz)
				if d>=.05: break
			if d<.0 or Vector2(nx-x,nz-z).length()>.4: continue
		x=nx; z=nz
	return Vector3(x,o.y,z)
