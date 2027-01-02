class_name Animatore extends RefCounted
# Mescola passo, guardia e azione su uno scheletro. Le azioni sono liste di chiavi [tempo di gioco, clip, tempo nella clip]
var sk:Skeleton3D; var N:int
var cur:=[]; var a:=[]; var b:=[]; var foto:=[]; var pf:=Vector3.ZERO; var fuso:=1.0; var durf:=.15
var fase:=0.0; var vel:=0.0; var ang:=0.0; var guardia:=0.0; var tor:=0.0
var az=null; var ta:=0.0; var giro:=0.0; var piega:=Vector3.ZERO; var fermo:=&"Sword_Idle"; var scossa:=0.0; var scdir:=0.0; var alt:=0.0; var volo:=0.0 # volo: altezza del salto
var passi:=[&"Walk",&"Jog_Fwd",&"Sprint"]; var tieni:=Vector3.ZERO; var onda:=Vector2.ZERO # il portamento di ogni specie: passo, busto, dondolio (quanto, quanto svelto)
var punta:=0.0; var alza:=-.12; var asse:=Vector3.UP # punta: quanto il polso porta la lama in avanti; alza: quanto la tiene alta (asse: la lama nella mano)
var alto:=[] ; var bs:={}
const SP=[1.35,3.6,6.3]
func _init(s:Skeleton3D):
	sk=s; Pose.carica(s); N=Pose.N
	for v in [cur,a,b,foto]: v.resize(N); v.fill(Quaternion.IDENTITY)
	for n in ["pelvis","spine_01","spine_02","spine_03","neck_01","Head","upperarm_r","hand_r","thigh_l","thigh_r"]: bs[n]=s.find_bone(n)
	alto.resize(N); alto.fill(false)
	for i in N:
		var p:=i
		while p>=0:
			if p==bs.spine_01: alto[i]=true
			p=s.get_bone_parent(p)
	Pose.leggi(fermo,0,cur)
# nuova azione: congela la posa di adesso e ci si stacca in `tempo` secondi
func azione(chiavi,tempo:=.12): az=chiavi; ta=0; stacca(tempo)
func stacca(tempo:float):
	for i in N: foto[i]=sk.get_bone_pose_rotation(i)
	pf=sk.get_bone_pose_position(1); fuso=0; durf=maxf(tempo,.01)
func _mix(o:Array,w:float,solo_alto:=false):
	if w<=0: return
	for i in range(1,N):
		if not solo_alto or alto[i]: cur[i]=(cur[i] as Quaternion).slerp(o[i],w)
func passo(dt:float,v:float,direz:float,guard:bool):
	vel+=(v-vel)*(1-exp(-dt*11)); var p:Vector3
	var ad:=wrapf(direz,-PI,PI); var ind:=absf(ad)>PI*.56; var t:=wrapf(ad-PI,-PI,PI) if ind else ad
	ang=lerp_angle(ang,t if vel>.3 else 0.0,1-exp(-dt*12)); var T:float=Time.get_ticks_msec()/1000.0+N
	p=Pose.leggi(fermo,fmod(T,Pose.clip[fermo].l),cur)
	if vel>.08:
		var L:Array=passi; var i:=0 if vel<SP[1] else 1; var f:=clampf((vel-SP[i])/(SP[i+1]-SP[i]),0,1)
		var dur:=lerpf(Pose.clip[L[i]].l,Pose.clip[L[i+1]].l,f); fase=fposmod(fase+dt/dur*(-1.0 if ind else 1.0)*maxf(vel/SP[i] if vel<SP[0] or L[i]==L[i+1] else 1.0,.45),1.0)
		var pa:=Pose.leggi(L[i],fase*Pose.clip[L[i]].l,a); var pb:=Pose.leggi(L[i+1],fase*Pose.clip[L[i+1]].l,b); var w:=clampf(vel/.9,0,1)
		for k in range(1,N): cur[k]=(cur[k] as Quaternion).slerp((a[k] as Quaternion).slerp(b[k],f),w*(.62 if alto[k] and vel<5 else 1.0))
		p=p.lerp(pa.lerp(pb,f),w)
	guardia=move_toward(guardia,1.0 if guard else 0.0,dt*9)
	if guardia>0: Pose.leggi(&"Sword_Block",.42+.03*sin(T*2),a); _mix(a,smoothstep(0,1,guardia),true)
	if az!=null:
		ta+=dt; var k0=az[0]; var k1=az[-1]
		for i in az.size()-1:
			if ta>=az[i][0]: k0=az[i]; k1=az[i+1]
		var u:=clampf((ta-k0[0])/maxf(k1[0]-k0[0],.001),0,1)
		if k0.size()>3 and k0[3]: u=1-pow(1-u,3) # arriva in fretta e poi tiene: e' la posa che si legge
		elif k0.size()>3: u=u*u
		p=Pose.leggi(k0[1],lerpf(k0[2],k1[2] if k1[1]==k0[1] else k0[2],u),cur)
		if k1[1]!=k0[1]: p=p.lerp(Pose.leggi(k1[1],k1[2],b),u); _mix(b,u)
	# anche verso dove si cammina, busto verso il bersaglio
	var gy:=ang if az==null else 0.0; tor=lerp_angle(tor,gy,1-exp(-dt*14))
	if absf(tor)>.01 or absf(giro)>.001:
		_gira(bs.pelvis,Vector3.UP,tor+giro)
		for n in ["spine_01","spine_02","spine_03"]: _gira(bs[n],Vector3.UP,-tor/3.0)
	if az==null and guardia<.5:
		if onda.x>0: _gira(bs.pelvis,Vector3.BACK,sin(T*onda.y)*onda.x*.5); _gira(bs.spine_02,Vector3.BACK,-sin(T*onda.y-.7)*onda.x*1.4)
		if tieni!=Vector3.ZERO: _gira(bs.spine_01,Vector3.RIGHT,tieni.x); _gira(bs.spine_01,Vector3.UP,tieni.y); _gira(bs.neck_01,Vector3.UP,-tieni.y*.8); _gira(bs.neck_01,Vector3.RIGHT,-tieni.x*.6); _gira(bs.spine_02,Vector3.BACK,tieni.z)
	if piega!=Vector3.ZERO: _gira(bs.spine_01,Vector3.RIGHT,piega.x); _gira(bs.spine_01,Vector3.UP,piega.y); _gira(bs.pelvis,Vector3.BACK,piega.z)
	if punta>.001: _punta(bs.hand_r)
	if scossa>.001: _gira(bs.spine_02,Vector3(cos(scdir),0,-sin(scdir)),-scossa); scossa*=exp(-dt*9)
	fuso=minf(1,fuso+dt/durf)
	if fuso<1:
		var w:=fuso*fuso*(3-2*fuso)
		for i in range(1,N): cur[i]=(foto[i] as Quaternion).slerp(cur[i],w)
		p=pf.lerp(p,w)
	for i in range(1,N): sk.set_bone_pose_rotation(i,cur[i])
	sk.set_bone_pose_position(1,p+Vector3(0,0,alt+volo)) # la radice guarda in alto lungo z
func _punta(i:int):
	var g:=Quaternion.IDENTITY; var p:=sk.get_bone_parent(i); var L:=[]
	while p>=0: L.push_front(p); p=sk.get_bone_parent(p)
	for k in L: g=g*(cur[k] as Quaternion if k>0 else sk.get_bone_rest(0).basis.get_rotation_quaternion())
	var v:Vector3=(g*(cur[i] as Quaternion)*asse).normalized(); var f:=Vector3(0,alza,1).normalized()
	if v.dot(f)<-.999: return
	cur[i]=g.inverse()*Quaternion.IDENTITY.slerp(Quaternion(v,f),punta)*g*cur[i]
func _gira(i:int,asse:Vector3,q:float):
	# rotazione in spazio modello, riportata sull'osso
	if absf(q)<.0005: return
	var g:=Quaternion.IDENTITY; var p:=sk.get_bone_parent(i); var L:=[]
	while p>=0: L.push_front(p); p=sk.get_bone_parent(p)
	for k in L: g=g*(cur[k] as Quaternion if k>0 else sk.get_bone_rest(0).basis.get_rotation_quaternion())
	cur[i]=g.inverse()*Quaternion(asse,q)*g*cur[i]
