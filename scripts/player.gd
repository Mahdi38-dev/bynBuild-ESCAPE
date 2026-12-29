extends CharacterBody3D

const WALK_SPEED := 4.0
const RUN_SPEED := 6.4
const JUMP_VELOCITY := 4.5
var health := 100.0
var hunger := 85.0
var thirst := 80.0
var stamina := 100.0
var inventory := {"food":0,"water":0,"wood":0,"med":0}
var message := "Find supplies. Get out alive."
var third_person := false
var inventory_open := false
var camera_pivot: Node3D
var camera: Camera3D
var interaction_target: Area3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	col.shape = capsule
	col.position.y = 0.9
	add_child(col)
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.36
	cm.height = 1.75
	body.mesh = cm
	body.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.19,0.25,0.22)
	body.material_override = material
	add_child(body)
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0,0,0)
	camera.current = true
	camera_pivot.add_child(camera)
	_set_camera_mode()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	if event is InputEventScreenDrag:
		_rotate_camera(event.relative)
	if event.is_action_pressed("camera_toggle"):
		third_person = not third_person
		_set_camera_mode()
	if event.is_action_pressed("interact"):
		_interact()
	if event.is_action_pressed("inventory"):
		inventory_open = not inventory_open
		message = "Inventory opened." if inventory_open else "Inventory closed."
	if event.is_action_pressed("use_food"):
		use_food()
	if event.is_action_pressed("use_water"):
		use_water()
	if event.is_action_pressed("use_med"):
		use_med()
	if event.is_action_pressed("save_game"):
		get_tree().current_scene.save_game()
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and event.keycode == KEY_F5:
		get_tree().current_scene.save_game()

func _rotate_camera(delta: Vector2) -> void:
	rotate_y(-delta.x * 0.0025)
	camera_pivot.rotate_x(-delta.y * 0.0025)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x,-1.2,1.2)

func _set_camera_mode() -> void:
	if not camera: return
	camera.position = Vector3(0,0.35,3.8) if third_person else Vector3.ZERO
	camera.rotation = Vector3.ZERO
	camera.fov = 75 if not third_person else 68

func _physics_process(delta: float) -> void:
	if health <= 0.0:
		velocity = Vector3.ZERO
		return
	if not is_on_floor(): velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor(): velocity.y = JUMP_VELOCITY
	var input_dir := Input.get_vector("move_left","move_right","move_forward","move_back")
	var direction := (transform.basis * Vector3(input_dir.x,0,input_dir.y)).normalized()
	var running := Input.is_action_pressed("run") and stamina > 1.0 and input_dir.length() > 0.1
	var speed := RUN_SPEED if running else WALK_SPEED
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x,0,WALK_SPEED)
		velocity.z = move_toward(velocity.z,0,WALK_SPEED)
	move_and_slide()
	stamina = maxf(0,stamina - delta*13) if running else minf(100,stamina + delta*8)
	hunger = maxf(0,hunger-delta*0.035)
	thirst = maxf(0,thirst-delta*0.055)
	if hunger <= 0 or thirst <= 0: health = maxf(0,health-delta*1.2)
	if health <= 0: message = "You died. Reload the last save (F5 to save)."
	_update_target()

func _update_target() -> void:	
	interaction_target = null
	var areas := get_tree().get_nodes_in_group("collectable")
	var nearest := 2.4
	for n in areas:
		if n is Area3D and global_position.distance_to(n.global_position) < nearest:
			nearest = global_position.distance_to(n.global_position)
			interaction_target = n
	if interaction_target:
		message = "Press E to collect %s" % interaction_target.name

func _interact() -> void:
	if interaction_target and is_instance_valid(interaction_target):
		var kind: String = interaction_target.get_meta("kind","wood")
		inventory[kind] = int(inventory.get(kind,0))+1
		message = "Collected %s" % interaction_target.name
		interaction_target.queue_free()
		interaction_target = null
	else:
		message = "Nothing to interact with nearby."

func use_food() -> void:
	if inventory.food > 0:
		inventory.food -= 1
		hunger = minf(100,hunger+35)
		message = "You ate canned food."
	else: message = "No food in your bag."

func use_water() -> void:
	if inventory.water > 0:
		inventory.water -= 1
		thirst = minf(100,thirst+40)
		message = "You drank water."
	else: message = "No water in your bag."

func use_med() -> void:
	if inventory.med > 0:
		inventory.med -= 1
		health = minf(100,health+45)
		message = "Wounds treated."
	else: message = "No medical supplies."
