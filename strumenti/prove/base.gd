extends SceneTree
# base delle prove sul gioco intero
var G; var out:=OS.get_environment("USCITA"); var variante:=OS.get_environment("VARIANTE"); var nf:=0
func _init(): go()
func go():
	await process_frame
	root.size=Vector2i(1280,720); G=load("res://scene/gioco.tscn").instantiate(); root.add_child(G); await process_frame; await prova(); print("FINE"); await G.esci()
func prova(): pass
func ok(n:String,v:bool,x=""): print("OK  " if v else "NO  ",n," ",x)
func fr(n:=1):
	for i in n: await process_frame
func sec(s:float): await create_timer(s,true,false,true).timeout
func aspetta(s:float):
	var t:float=G.now; var i:=0
	while G.now<t+s and i<20000: i+=1; await process_frame
func fino(f:Callable,mx:=10.0)->bool:
	var t:=Time.get_ticks_msec()/1000.0
	while not f.call():
		await process_frame
		if Time.get_ticks_msec()/1000.0>t+mx: return false
	return true
func foto(n:=""): await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/%s.jpg"%[out,n if n else "g%d"%nf],.86); nf+=1
func libero(): return await fino(func(): return G.passo_f==null and G.nero<.02 and G.neroT==0,8)
func carta(k:String):
	for c in G.M.R.find_children("*","Carta",true,false):
		if c.chiave.begins_with(k) and not c.spenta: c.scelta.emit(); return true
	print("NO   manca il pulsante ",k); return false
func nuova(w:="normanna"): G.S=Salva.nuova(); G.S.w=w; G.tipI=9; G._rinasci(); G.torna(); G.nero=0; G.neroT=0
func vai(x,z,y:=0.0):
	var n:=Terreno.zona_di(z)
	if n!=G.zona: G.entra(n); G.popola()
	G.metti(x,z,y)
func solo(e):
	for o in G.E.duplicate():
		if o!=e: G.E.erase(o); o.queue_free()
func tocca(n:String): var e:=InputEventAction.new(); e.action=n; e.pressed=true; Input.parse_input_event(e); await fr(2); e=e.duplicate(); e.pressed=false; Input.parse_input_event(e); await fr(2)
