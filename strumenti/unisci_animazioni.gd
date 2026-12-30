extends SceneTree
# Unisce i due pacchetti di Quaternius in una sola libreria, sullo scheletro del secondo.
# Uso: godot --headless --path . -s strumenti/unisci_animazioni.gd
func _init():
	var a:Node=load("res://modelli/animazioni1.glb").instantiate()
	var b:Node=load("res://modelli/animazioni2.glb").instantiate()
	var s1:Skeleton3D=a.find_children("*","Skeleton3D")[0]
	var s2:Skeleton3D=b.find_children("*","Skeleton3D")[0]
	var nomi:={}
	for i in s1.get_bone_count():
		var o:=s1.get_bone_global_rest(i).origin; var m:=-1; var d:=0.004
		for j in s2.get_bone_count():
			var e:=s2.get_bone_global_rest(j).origin.distance_to(o)
			if e<d and s2.get_bone_name(j) not in nomi.values(): d=e; m=j
		if m<0: print("senza corrispondenza: ",s1.get_bone_name(i))
		else: nomi[s1.get_bone_name(i)]=s2.get_bone_name(m)
	var lib:=AnimationLibrary.new()
	for f in [a,b]:
		var ap:AnimationPlayer=f.find_children("*","AnimationPlayer")[0]
		for n in ap.get_animation_list():
			if n=="A_TPose" or n=="RESET" or lib.has_animation(n): continue
			var an:Animation=ap.get_animation(n).duplicate(true)
			for t in an.get_track_count():
				var p:=an.track_get_path(t); var o:=String(p.get_concatenated_subnames())
				an.track_set_path(t,NodePath("Skeleton3D:"+(nomi.get(o,o) if f==a else o)))
			lib.add_animation(n,an)
	ResourceSaver.save(lib,"res://risorse/animazioni.res")
	var r:=Node3D.new(); r.name="Scheletro"
	var s:=s2.duplicate() as Skeleton3D
	for c in s.get_children(): s.remove_child(c); c.free()
	s.name="Skeleton3D"; r.add_child(s); s.owner=r; s.reset_bone_poses()
	var pl:=AnimationPlayer.new(); pl.name="AnimationPlayer"; r.add_child(pl); pl.owner=r
	pl.add_animation_library("",load("res://risorse/animazioni.res"))
	var ps:=PackedScene.new(); ps.pack(r); ResourceSaver.save(ps,"res://scene/scheletro.tscn")
	print("animazioni ",lib.get_animation_list().size()," ossa ",s.get_bone_count()," figli ",s.get_child_count())
	# analisi: istanti in cui la punta della lama e' piu' veloce
	root.add_child(r); var h:=s.find_bone("hand_r"); var hh:=s.find_bone("foot_r")
	for n in lib.get_animation_list():
		if not ("Sword" in n or "Shield" in n or "Melee" in n or "Punch" in n or "Throw" in n or "Scratch" in n or "Chopp" in n or "Consume" in n): continue
		pl.play(n); var an:=lib.get_animation(n); var pp=null; var v:=[]; var o:=[]
		for k in int(an.length*30)+1:
			pl.seek(k/30.0,true); var tip:=s.get_bone_global_pose(h)*Vector3(0,.1,.9)
			if pp!=null: v.append([k/30.0,tip.distance_to(pp)*30,tip])
			pp=tip
		for i in range(1,v.size()-1):
			if v[i][1]>v[i-1][1] and v[i][1]>=v[i+1][1] and v[i][1]>5: o.append("%.2f:%d %s"%[v[i][0],v[i][1],v[i][2].snapped(Vector3.ONE*.1)])
		print(n," ",snappedf(an.length,.01)," | "," | ".join(o))
	quit()
