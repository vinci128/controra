extends SceneTree
# Scrive le licenze del motore e delle sue librerie accanto al gioco: -s strumenti/licenze.gd -- <file>
func _init():
	var f:=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE); f.store_string("Godot Engine\n\n"+Engine.get_license_text()+"\n\nComponenti di terze parti\n")
	for c in Engine.get_copyright_info():
		f.store_string("\n"+c.name+"\n")
		for p in c.parts: f.store_string("  "+"\n  ".join(p.copyright)+"\n  Licenza: "+p.license+"\n")
	var L:=Engine.get_license_info()
	for k in L: f.store_string("\n---- "+k+" ----\n"+L[k]+"\n")
	f.close(); quit()
