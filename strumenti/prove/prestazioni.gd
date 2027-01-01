extends "base.gd"
# tempo 100
# al naturale
# millisecondi per fotogramma a ogni focara (variante: zone separate da virgola). Va lanciata da sola
func prova():
	root.size=Vector2i(1600,900); await sec(.3); print("gpu a ",root.get_texture().get_size()); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps=0; nuova(); var rid=root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(rid,true)
	var zs:=(variante if variante else "terra,segrete,peschici,vieste,monte,tremiti,salento,calena,umbra,uria").split(",")
	for z in zs:
		var L:=[]
		for f in Terreno.gioco().focare: if Terreno.zona_di(f.z)==z: L.append([f.x,f.z+1.5,f.yaw])
		var c0:=Time.get_ticks_msec(); vai(L[0][0],L[0][1],L[0][2]); await fr(3); var car:=Time.get_ticks_msec()-c0; await sec(1.0)
		for q in L:
			for y in [0.0,PI]:
				vai(q[0],q[1],q[2]+y); G.P.inv=99; await fr(20); var g:=0.0; var cp:=0.0; var ph:=0.0; var t0:=Time.get_ticks_usec(); var pe:=0; var u:=t0
				for i in 60: await process_frame; var n:=Time.get_ticks_usec(); pe=maxi(pe,n-u); u=n; g+=RenderingServer.viewport_get_measured_render_time_gpu(rid); cp+=RenderingServer.viewport_get_measured_render_time_cpu(rid)+RenderingServer.get_frame_setup_time_cpu(); ph+=Performance.get_monitor(Performance.TIME_PROCESS)*1000+Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000
				print("%s %d,%d %.1f: gpu %.1f cpu disegno %.1f script %.1f  medio %.1f peggiore %.1f ms (carico %d)"%[z,q[0],q[1],y,g/60,cp/60,ph/60,(u-t0)/60000.0,pe/1000.0,car])
