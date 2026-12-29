extends CanvasLayer

var stats_label: Label
var hint_label: Label
var panel: PanelContainer
var inventory_label: Label
var player_ref: CharacterBody3D
var touch_root: Control

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	stats_label = Label.new()
	stats_label.position = Vector2(18, 14)
	stats_label.add_theme_font_size_override("font_size", 17)
	stats_label.add_theme_color_override("font_color", Color(0.92, 0.96, 0.92))
	stats_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.9))
	stats_label.add_theme_constant_override("shadow_offset_x", 2)
	stats_label.add_theme_constant_override("shadow_offset_y", 2)
	root.add_child(stats_label)
	hint_label = Label.new()
	hint_label.anchor_left = 0.5
	hint_label.anchor_right = 0.5
	hint_label.anchor_top = 0.76
	hint_label.anchor_bottom = 0.76
	hint_label.position = Vector2(-220, 0)
	hint_label.size = Vector2(440, 42)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 18)
	hint_label.add_theme_color_override("font_color", Color(1.0,0.85,0.55))
	root.add_child(hint_label)
	panel = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.position = Vector2(-150,-110)
	panel.size = Vector2(300,220)
	panel.visible = false
	root.add_child(panel)
	inventory_label = Label.new()
	inventory_label.add_theme_font_size_override("font_size", 18)
	panel.add_child(inventory_label)
	_build_touch_controls(root)

func _button(parent: Control, text: String, pos: Vector2, size: Vector2, action: String, one_shot := false) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.modulate = Color(1,1,1,0.82)
	b.add_theme_font_size_override("font_size", 16)
	parent.add_child(b)
	if one_shot:
		b.pressed.connect(func(): Input.action_press(action); Input.action_release(action))
	else:
		b.button_down.connect(func(): Input.action_press(action))
		b.button_up.connect(func(): Input.action_release(action))
	return b

func _build_touch_controls(root: Control) -> void:
	var left := Control.new()
	left.anchor_left = 0
	left.anchor_top = 1
	left.anchor_bottom = 1
	left.position = Vector2(18,-170)
	left.size = Vector2(180,150)
	left.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(left)
	_button(left,"▲",Vector2(60,0),Vector2(54,48),"move_forward")
	_button(left,"◀",Vector2(0,52),Vector2(54,48),"move_left")
	_button(left,"▼",Vector2(60,52),Vector2(54,48),"move_back")
	_button(left,"▶",Vector2(120,52),Vector2(54,48),"move_right")
	var right := Control.new()
	right.anchor_left = 1
	right.anchor_right = 1
	right.anchor_top = 1
	right.anchor_bottom = 1
	right.position = Vector2(-250,-280)
	right.size = Vector2(235,265)
	right.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(right)
	_button(right,"قفز",Vector2(170,0),Vector2(62,45),"jump",true)
	_button(right,"طعام",Vector2(0,0),Vector2(52,45),"use_food",true)
	_button(right,"ماء",Vector2(58,0),Vector2(52,45),"use_water",true)
	_button(right,"علاج",Vector2(116,0),Vector2(50,45),"use_med",true)
	_button(right,"جري",Vector2(0,55),Vector2(62,48),"run")
	_button(right,"تفاعل",Vector2(75,55),Vector2(92,48),"interact",true)
	_button(right,"كاميرا",Vector2(75,112),Vector2(92,45),"camera_toggle",true)
	_button(right,"حقيبة",Vector2(0,112),Vector2(62,45),"inventory",true)
	_button(right,"حفظ",Vector2(0,165),Vector2(62,45),"save_game",true)

func update_stats(h: float, food: float, water: float, energy: float, items: Dictionary, hint: String) -> void:
	stats_label.text = "الصحة %d   الجوع %d   العطش %d   الطاقة %d" % [int(h),int(food),int(water),int(energy)]
	hint_label.text = hint
	var p := get_parent().get_node_or_null("Player")
	panel.visible = p != null and p.inventory_open
	if panel.visible:
		inventory_label.text = "الحقيبة\n\nطعام: %d\nماء: %d\nخشب: %d\nإسعافات: %d\n\nاستخدم F للطعام وR للماء وH للإسعافات" % [items.get("food",0),items.get("water",0),items.get("wood",0),items.get("med",0)]
