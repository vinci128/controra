extends "base.gd"
# tempo 100
# ogni quadro della campana, del ricordo e dei due finali, con tutti gli aiuti: davanti alla telecamera non c'e' un muro, e c'e' una foto per quadro
var maglie:={}
func libera()->Array: # [metri liberi al centro, quanti raggi su nove sbattono entro tre metri]
	var c:Camera3D=G.cam; var o:=c.global_position; var v:=root.get_visible_rect().size; var ce:=99.0; var n:=0
	var M:Array=G.Z.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.mesh and m.is_visible_in_tree() and (m.global_transform*m.get_aabb()).grow(.1).intersects(AABB(o-Vector3.ONE*8,Vector3.ONE*16)))
	for i in 9:
		var d:=c.project_ray_normal(Vector2(v.x*(.2+.3*(i%3)),v.y*(.2+.25*(i/3)))); var l:=99.0
		for m in M:
			if not maglie.has(m.mesh): maglie[m.mesh]=m.mesh.generate_triangle_mesh()
			var t:TriangleMesh=maglie[m.mesh]; if t==null: continue
			var I:Transform3D=m.global_transform.affine_inverse(); var r:=t.intersect_segment(I*o,I*(o+d*8)); if r: l=minf(l,(m.global_transform*(r.position as Vector3)).distance_to(o))
		if l<3: n+=1
		if i==4: ce=l
	return [ce,n]
func gira(n:String,L:Array):
	G.M.scena(L,G.torna)
	for i in L.size():
		await libero(); await sec(.7); var r:=libera()
		if L[i].has("rintocchi"): ok("  suona la campana",G.campana.playing)
		ok("%s %d di %d"%[n,i+1,L.size()],r[0]>3 and r[1]<=3,r); await foto("%s_%d"%[n,i+1])
		if i<L.size()-1: G.M._avanti(); await fr(3)
	G.M._fine_scena(); await fr(3); await libero()
func prova():
	nuova(); var S:Dictionary=Terreno.gioco().scene; var tutti:={baborca=4,fiordaliso=4,campanaccio=2,nunzia=2,serraglia=2,rocco=3,puparo=2,masciara=2,cristalda=2,converso=2,nunziata=1,nome=2}
	vai(0,1213); await gira("campana",S.campana.duplicate(true)); await gira("sogno",S.sogno.duplicate(true)); await gira("ricordo",S.ricordo.duplicate(true))
	for k in ["risveglio","resta"]: G.S.npc=tutti.duplicate(); var L:Array=S[k].duplicate(true); G.so.quadri(L,k=="risveglio"); await gira(k,L)
	# l'ultimo quadro: chi se ne andava si ferma e si gira, e il piccolo lo raggiunge
	G.M.scena([S.risveglio[-1].duplicate(true)],G.torna); await libero(); var a=G.so.folla[0]; var b=G.so.folla[1]; var y0:float=a.yaw; await sec(10.5)
	ok("alla fine ci si gira",absf(angle_difference(a.yaw,y0))>2.4 and a.sp==0 and a.position.distance_to(b.position)<1.4,[y0,a.yaw,a.position.distance_to(b.position)]); await foto("ultimo"); G.M._fine_scena(); await libero()
