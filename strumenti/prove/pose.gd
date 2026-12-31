extends "base.gd"
# tempo 100
# quanti nemici visibili hanno ancora le braccia aperte (posa a T), zona per zona
func tpose(e)->bool:
	var b:int=e.sk.find_bone("upperarm_l"); return e.sk.get_bone_pose_rotation(b).angle_to(e.sk.get_bone_rest(b).basis.get_rotation_quaternion())<.02
func posa(e)->Array: return range(1,Pose.N).map(func(b): return e.sk.get_bone_pose_rotation(b))
func prova():
	nuova()
	for q in [[0,-64],[0,60],[64,-656],[0,-540],[0,-1175],[50,2005],[0,922],[-10,1096],[0,2625],[0,2662],[4,3092],[0,3307]]:
		vai(q[0],q[1]); G.P.inv=99; await fr(1); var pr:=0; var vis:=0; for e in G.E: pr+=int(e.vis.visible and tpose(e))
		await fr(12); var n:=0; var mo:=0; var P0:={}
		for e in G.E:
			if e.vis.visible: vis+=1; n+=int(tpose(e)); P0[e]=posa(e)
		await fr(30)
		for e in P0: mo+=int(posa(e)!=P0[e])
		ok("%s %s"%[G.zona,q],n==0 and pr==0 and mo==vis,"visibili %d, a T subito %d, a T dopo %d, animati %d"%[vis,pr,n,mo])
	vai(0,8); await sec(.5); G.cam.fov=25; await foto("ulivi")
