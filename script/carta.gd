class_name Carta extends PanelContainer
# Un riquadro che si puo' scegliere con mouse, tastiera o controller e cresce con il suo testo
signal scelta
var spenta:=false; var sel:=false; var stile:=""; var chiave:=""; var nota:=false
const SF={rosso=Color(.59,.16,.11),scuro=Color(.1,.065,.1,.86),carta=Color(.2,.125,.165),blu=Color(.12,.165,.22)}
const BO={rosso=Color(.75,.3,.2),scuro=Color(.95,.91,.85,.4),carta=Color(.42,.29,.3),blu=Color(.26,.38,.48)}
func _init(st:="carta"):
	stile=st; focus_mode=FOCUS_ALL; mouse_default_cursor_shape=CURSOR_POINTING_HAND
	mouse_entered.connect(func(): if not nota and not has_focus(): grab_focus())
	focus_entered.connect(aggiorna); focus_exited.connect(aggiorna)
func _ready(): aggiorna()
func aggiorna():
	var s:=StyleBoxFlat.new(); s.bg_color=Color(.36,.2,.17) if sel else SF[stile]; s.border_color=Color(.93,.74,.4) if sel or has_focus() else BO[stile]; s.set_border_width_all(3 if has_focus() else 1); s.set_corner_radius_all(4); var e:=0 if has_focus() else 2
	s.content_margin_left=16+e; s.content_margin_right=16+e; s.content_margin_top=8+e; s.content_margin_bottom=8+e
	if has_focus() and not nota: s.bg_color=s.bg_color.lightened(.09)
	add_theme_stylebox_override("panel",s); modulate.a=.5 if spenta else 1.0
func _gui_input(e):
	if spenta or nota: return
	if e is InputEventMouseButton and e.button_index==1 and e.pressed or e.is_action_pressed("ui_accept") and not e.is_echo(): accept_event(); scelta.emit()
