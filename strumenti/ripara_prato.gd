extends SceneTree
# La collina di Peschici: l'esportazione aveva infossato i triangoli verdi del terreno come fossero chiome d'albero, e tra l'uno e l'altro restavano buchi neri.
# Li rialza e ridà loro il colore, nelle risorse e negli originali di strumenti/origine/peschici. Rilanciarlo non cambia nulla. Uso: godot --headless --path . -s strumenti/ripara_prato.gd
func _init():
	var d:="res://strumenti/origine/"; var MD:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(d+"mondo.json")); var B:=FileAccess.get_file_as_bytes(d+"mondo.bin.gz").decompress_dynamic(-1,FileAccess.COMPRESSION_GZIP); var N:={}
	for g in MD.gruppi:
		if not (g.k as String).begins_with("peschici|mondo"): continue
		var n:int=int(g.n)*3; var F:=B.slice(int(g.o),int(g.o)+n*12).to_float32_array(); var co:int=int(g.o)+n*12
		for i in range(0,n,3):
			var j:=co+i*3; var r:=float(B[j]); var v:=float(B[j+1]); var b_:=float(B[j+2])
			if not (v>b_*1.05 and v>r*1.03 and v<r*1.21 and v>60 and v<176): continue
			var a:=Vector3(F[i*3],F[i*3+1],F[i*3+2]); var b:=Vector3(F[i*3+3],F[i*3+4],F[i*3+5]); var c:=Vector3(F[i*3+6],F[i*3+7],F[i*3+8]); var m:=(b-a).cross(c-a); var ar:=m.length()*.5
			if ar<.3: continue
			m/=ar*2
			if m.y>.3: N[chiave((a+b+c)/3-m*.22)]=[m*.22,Color8(int(r),int(v),int(b_)).srgb_to_linear()]
	var tot:=0
	for q in ["res://risorse/zone/",d+"peschici/"]:
		for f in DirAccess.get_files_at(q):
			if not f.begins_with("peschici_mondo_") or f.ends_with("_forma.res"): continue
			var me:ArrayMesh=load(q+f); var A:=me.surface_get_arrays(0); var V:PackedVector3Array=A[0]; var C:PackedColorArray=A[Mesh.ARRAY_COLOR]; var k:=0
			for i in range(0,V.size(),3):
				var o=N.get(chiave((V[i]+V[i+1]+V[i+2])/3)); if o==null or C[i].g>o[1].g*.6: continue
				for e in 3: V[i+e]+=o[0]; C[i+e]=o[1]
				k+=1
			if k==0: continue
			A[0]=V; A[Mesh.ARRAY_COLOR]=C; var mat:=me.surface_get_material(0); var fo:=me.surface_get_format(0); me.clear_surfaces(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A,[],{},fo&Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); me.surface_set_material(0,mat); ResourceSaver.save(me,q+f,ResourceSaver.FLAG_COMPRESS); tot+=k; print(q+f," ",k)
	print("rialzati ",tot," di ",N.size()); quit()
func chiave(p:Vector3)->Vector3i: return Vector3i((p*20).round())
