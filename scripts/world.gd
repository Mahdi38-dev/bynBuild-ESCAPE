extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
var player
var ui
var day_time := 0.18

func _ready() -> void:
	_build_environment()
	_build_cabin()
	_spawn_resources()
	_spawn_player()
	_build_ui()
	_load_game()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	day_time = fmod(day_time + delta * 0.0007, 1.0)
	var sun := get_node_or_null("Sun") as DirectionalLight3D
	if sun:
		sun.rotation.x = -0.25 + sin(day_time * TAU) * 0.55
		sun.light_energy = 0.25 + maxf(0.0, sin(day_time * TAU)) * 0.8
	if ui and player:
		ui.update_stats(player.health, player.hunger, player.thirst, player.stamina, player.inventory, player.message)

func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name
	body.position = pos
	parent.add_child(body)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mesh.mesh = bm
	mesh.material_override = _mat(color)
	body.add_child(mesh)
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	shape.shape = bs
	body.add_child(shape)
	return body

func _build_environment() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.035, 0.065, 0.11)
	sky_mat.sky_horizon_color = Color(0.22, 0.27, 0.30)
	sky_mat.ground_bottom_color = Color(0.035, 0.045, 0.04)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.34, 0.39, 0.46)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.30, 0.36, 0.39)
	env.fog_density = 0.012
	env_node.environment = env
	add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-28, -35, 0)
	sun.light_color = Color(0.72, 0.78, 0.83)
	sun.light_energy = 0.65
	sun.shadow_enabled = true
	add_child(sun)
	_box(self, "ForestGround", Vector3(0,-0.6,0), Vector3(100,1,100), Color(0.12,0.17,0.13))
	# Rocky slopes and tree silhouettes frame the cabin clearing.
	for i in range(22):
		var a := float(i) * TAU / 22.0
		var r := 18.0 + float(i % 4) * 2.0
		var tree := Node3D.new()
		tree.position = Vector3(cos(a)*r, 0, sin(a)*r)
		add_child(tree)
		var trunk := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.22
		cyl.bottom_radius = 0.38
		cyl.height = 4.0
		trunk.mesh = cyl
		trunk.position.y = 2.0
		trunk.material_override = _mat(Color(0.16,0.11,0.075))
		tree.add_child(trunk)
		var crown := MeshInstance3D.new()
		var cone := SphereMesh.new()
		cone.radius = 1.8
		cone.height = 3.5
		crown.mesh = cone
		crown.position.y = 4.2
		crown.material_override = _mat(Color(0.055,0.12,0.085))
		tree.add_child(crown)
	# distant mountain masses
	for i in range(7):
		var peak := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.1
		pm.bottom_radius = 8.0
		pm.height = 16.0 + float(i%3)*4.0
		peak.mesh = pm
		peak.position = Vector3(-38 + i*13, 5.5, -38 - (i%2)*8)
		peak.material_override = _mat(Color(0.12,0.15,0.16))
		add_child(peak)

func _build_cabin() -> void:
	var cabin := Node3D.new()
	cabin.name = "AbandonedCabin"
	cabin.position = Vector3(0,0,0)
	add_child(cabin)
	var wood := Color(0.25,0.19,0.13)
	var dark := Color(0.10,0.105,0.095)
	_box(cabin,"Floor",Vector3(0,0.15,0),Vector3(9,0.3,7),Color(0.20,0.16,0.12))
	_box(cabin,"BackWall",Vector3(0,1.9,-3.5),Vector3(9,3.5,0.25),wood)
	_box(cabin,"LeftWall",Vector3(-4.5,1.9,0),Vector3(0.25,3.5,7),wood)
	_box(cabin,"RightWall",Vector3(4.5,1.9,0),Vector3(0.25,3.5,7),wood)
	_box(cabin,"FrontLeft",Vector3(-3.25,1.9,3.5),Vector3(2.5,3.5,0.25),wood)
	_box(cabin,"FrontRight",Vector3(3.25,1.9,3.5),Vector3(2.5,3.5,0.25),wood)
	_box(cabin,"Roof",Vector3(0,3.85,0),Vector3(9.5,0.3,7.5),dark)
	_box(cabin,"BedFrame",Vector3(-2.5,0.55,-1.6),Vector3(2.4,0.55,1.2),Color(0.22,0.14,0.09))
	_box(cabin,"Mattress",Vector3(-2.5,0.9,-1.6),Vector3(2.2,0.25,1.05),Color(0.30,0.31,0.28))
	_box(cabin,"Table",Vector3(2.1,0.8,-1.2),Vector3(1.7,0.15,1.0),Color(0.18,0.12,0.075))
	_box(cabin,"TableLeg",Vector3(2.1,0.4,-1.2),Vector3(0.15,0.8,0.15),Color(0.12,0.09,0.06))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0,2.8,0)
	lamp.light_color = Color(1.0,0.63,0.32)
	lamp.light_energy = 1.4
	lamp.omni_range = 8
	lamp.shadow_enabled = true
	cabin.add_child(lamp)
	# Exterior porch and a broken sign.
	_box(self,"Porch",Vector3(0,0.05,5.0),Vector3(5,0.2,2.8),Color(0.16,0.12,0.085))

func _spawn_resources() -> void:
	var items := [{"name":"Water Bottle","kind":"water","pos":Vector3(2.0,0.55,-1.0),"color":Color(0.15,0.55,0.75)}, {"name":"Canned Food","kind":"food","pos":Vector3(2.7,0.55,-1.0),"color":Color(0.68,0.38,0.12)}, {"name":"Firewood","kind":"wood","pos":Vector3(-1.5,0.35,4.6),"color":Color(0.35,0.20,0.10)}, {"name":"First Aid Kit","kind":"med","pos":Vector3(-2.0,1.2,-1.6),"color":Color(0.75,0.12,0.10)}]
	for data in items:
		var area := Area3D.new()
		area.name = data.name
		area.add_to_group("collectable")
		area.set_meta("kind",data.kind)
		area.position = data.pos
		var mesh := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.22
		mesh.mesh = sphere
		mesh.material_override = _mat(data.color,0.35)
		area.add_child(mesh)
		var cs := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 1.5
		cs.shape = shape
		area.add_child(cs)
		add_child(area)

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0,1.2,1.2)
	add_child(player)

func _build_ui() -> void:
	var s := load("res://scripts/game_ui.gd")
	ui = CanvasLayer.new()
	ui.set_script(s)
	add_child(ui)

func _load_game() -> void:
	if FileAccess.file_exists("user://savegame.json"):
		var f := FileAccess.open("user://savegame.json",FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			player.position = Vector3(d.get("x",0.0),d.get("y",1.2),d.get("z",1.2))
			player.health = d.get("health",100.0)
			player.hunger = d.get("hunger",85.0)
			player.thirst = d.get("thirst",80.0)
			player.inventory = d.get("inventory",{"food":0,"water":0,"wood":0,"med":0})

func save_game() -> void:
	var d := {"x":player.position.x,"y":player.position.y,"z":player.position.z,"health":player.health,"hunger":player.hunger,"thirst":player.thirst,"inventory":player.inventory}
	var f := FileAccess.open("user://savegame.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	player.message = "Game saved."
