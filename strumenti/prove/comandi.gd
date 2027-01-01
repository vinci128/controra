extends "base.gd"
# tempo 100
# al naturale
# comandi veri: tastiera, controller e gemelli mandati da Steam
func tasto(k:Key,g:=true): var e:=InputEventKey.new(); e.physical_keycode=k; e.keycode=k; e.pressed=g; Input.parse_input_event(e)
func bot(b:int,g:=true): var e:=InputEventJoypadButton.new(); e.button_index=b; e.pressed=g; e.pressure=1.0 if g else 0.0; Input.parse_input_event(e)
func clic(k:Key): tasto(k); await sec(.1); tasto(k,false); await sec(.05)
func batti(b:int): bot(b); await fr(3); bot(b,false); await fr(3)
func fuoco()->String: var f=root.gui_get_focus_owner(); return f.chiave if f is Carta else "-"
func prova():
	await sec(1.2); ok("fuoco su Comincia",fuoco()=="Comincia",fuoco()); await clic(KEY_RIGHT); ok("freccia destra",fuoco()=="La storia",fuoco()); await clic(KEY_RIGHT); await clic(KEY_ENTER); await sec(.2); ok("Invio apre Comandi",G.M.scr=="comandi",G.M.scr); await foto("comandi")
	G.M._cambia("light","kb"); await sec(.3); await clic(KEY_J); await sec(.1); ok("rimappa",Salva.tasti("kb").light=="KJ",Salva.nome(Salva.tasti("kb").light)); G.M._cambia("heavy","kb"); await sec(.3); await clic(KEY_J); ok("scambio",Salva.tasti("kb").heavy=="KJ" and Salva.tasti("kb").light=="M2",Salva.tasti("kb").light); await clic(KEY_ESCAPE); ok("Esc torna al titolo",G.M.scr=="titolo"); Salva.O.kb={}; Salva.applica_tasti()
	await batti(0); await sec(.1); ok("A sul controller apre",G.M.scr!="titolo",G.M.scr); await batti(1); await sec(.1); ok("B torna",G.M.scr=="titolo",G.M.scr)
	nuova(); await sec(.4); await clic(KEY_ESCAPE); ok("Esc pausa",G.modo=="pausa" and G.M.scr=="pausa",G.modo); await clic(KEY_ESCAPE); ok("Esc riprende",G.modo=="gioco",G.modo); await clic(KEY_T); ok("T taccuino",G.M.scr=="taccuino"); await clic(KEY_T); ok("T chiude",G.modo=="gioco",G.modo)
	await sec(.4); await clic(KEY_SPACE); ok("Spazio schiva",G.P.st=="dodge",G.P.st); await sec(.8)
	bot(9); await fr(2); ok("LB guardia",G.I.guard); bot(9,false); await fr(2); ok("LB lasciato",not G.I.guard)
	# gemello subito dopo il controller: una sola azione. Il gioco scarta i gemelli solo se un controller e' collegato davvero
	if Input.get_connected_joypads().is_empty(): print("--  gemelli saltati: nessun controller collegato")
	else:
		await sec(.6); var st0:float=G.P.stm; bot(10); await fr(1); tasto(KEY_SPACE); await fr(2); bot(10,false); tasto(KEY_SPACE,false); await sec(.1); ok("gemello scartato",G.P.st=="atk",G.P.st); await sec(1)
		bot(6); await fr(1); tasto(KEY_ESCAPE); await fr(2); bot(6,false); tasto(KEY_ESCAPE,false); await sec(.2); ok("Menu e il suo gemello: una sola pausa",G.modo=="pausa",G.modo); G.torna()
	G.pausa("pausa"); await sec(.1); G.M.tast=true; var a0=fuoco(); var e:=InputEventJoypadMotion.new(); e.axis=1; e.axis_value=1; Input.parse_input_event(e); await sec(.2); var a1=fuoco(); e=e.duplicate(); e.axis_value=0; Input.parse_input_event(e); await sec(.3); ok("levetta: un passo solo",a1!=a0 and fuoco()==a1,[a0,a1,fuoco()])
