extends CharacterBody3D

@export var speed: float = 6.5
@export var jump_velocity: float = 8.5
@export var dodge_speed: float = 14.0
@export var gravity: float = 20.0

var projectile_scene: PackedScene = preload("res://Projectile.tscn")

var max_hp: int = 100
var hp: int = 100
var max_stamina: float = 100.0
var stamina: float = 100.0
var stamina_regen: float = 25.0

var is_dodging: bool = false
var is_attacking: bool = false
var mouse_sensitivity: float = 0.003

var camera_pivot: SpringArm3D
var muzzle: Marker3D
var melee_hitbox: Area3D
var stamina_bar: ProgressBar

func _ready() -> void:
	add_to_group("player")
	_build_player_nodes()
	_build_ui()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_player_nodes() -> void:
	var col := CollisionShape3D.new()
	col.shape = CapsuleShape3D.new()
	add_child(col)

	var mesh := MeshInstance3D.new()
	mesh.mesh = CapsuleMesh.new()
	add_child(mesh)

	muzzle = Marker3D.new()
	muzzle.position = Vector3(0, 0.2, -1.0)
	add_child(muzzle)

	melee_hitbox = Area3D.new()
	melee_hitbox.position = Vector3(0, 0, -1.2)
	melee_hitbox.monitoring = false
	var melee_col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.6, 1.6, 1.6)
	melee_col.shape = box
	melee_hitbox.add_child(melee_col)
	add_child(melee_hitbox)

	camera_pivot = SpringArm3D.new()
	camera_pivot.position = Vector3(0, 1.5, 0)
	camera_pivot.spring_length = 4.5
	add_child(camera_pivot)

	var cam := Camera3D.new()
	camera_pivot.add_child(cam)

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	stamina_bar = ProgressBar.new()
	stamina_bar.max_value = max_stamina
	stamina_bar.value = stamina
	stamina_bar.position = Vector2(30, 30)
	stamina_bar.size = Vector2(260, 24)
	canvas.add_child(stamina_bar)
	add_child(canvas)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-60), deg_to_rad(60))

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	# Гравитация
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Прыжок по клавише C (или Enter / ui_accept)
	var want_jump: bool = Input.is_key_pressed(KEY_C) or Input.is_action_just_pressed("ui_accept")
	if want_jump and is_on_floor() and not is_dodging and stamina >= 10.0:
		stamina -= 10.0
		velocity.y = jump_velocity

	# Восстановление стамины
	if not is_dodging and not is_attacking:
		stamina = min(max_stamina, stamina + stamina_regen * delta)

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	# Перекат (по действию dodge или Shift)
	var want_dodge: bool = Input.is_action_just_pressed("dodge") or Input.is_key_pressed(KEY_SHIFT)
	if want_dodge and is_on_floor() and not is_dodging and not is_attacking and stamina >= 25.0:
		start_dodge(direction)

	if is_dodging:
		pass
	elif direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	if Input.is_action_just_pressed("attack_melee") and not is_attacking and not is_dodging and stamina >= 20.0:
		melee_attack()

	if Input.is_action_just_pressed("attack_ranged") and not is_attacking and not is_dodging and stamina >= 15.0:
		ranged_attack()

	if stamina_bar != null:
		stamina_bar.value = stamina

	move_and_slide()

func start_dodge(dir: Vector3) -> void:
	stamina -= 25.0
	is_dodging = true
	var dodge_dir: Vector3 = dir if dir != Vector3.ZERO else -transform.basis.z
	velocity.x = dodge_dir.x * dodge_speed
	velocity.z = dodge_dir.z * dodge_speed
	await get_tree().create_timer(0.35).timeout
	is_dodging = false

func melee_attack() -> void:
	stamina -= 20.0
	is_attacking = true
	melee_hitbox.monitoring = true
	await get_tree().create_timer(0.25).timeout

	for body in melee_hitbox.get_overlapping_bodies():
		if body != self and body.has_method("take_damage"):
			body.take_damage(35)

	melee_hitbox.monitoring = false
	await get_tree().create_timer(0.2).timeout
	is_attacking = false

func ranged_attack() -> void:
	if projectile_scene == null:
		return
	stamina -= 15.0
	is_attacking = true
	var proj: Node3D = projectile_scene.instantiate()
	get_tree().current_scene.add_child(proj)
	proj.global_transform = muzzle.global_transform
	await get_tree().create_timer(0.3).timeout
	is_attacking = false

func take_damage(amount: int) -> void:
	if is_dodging:
		print("Увернулся от удара!")
		return
	hp -= amount
	print("Игрок получил урона: ", amount, " | HP: ", hp)
	if hp <= 0:
		print("YOU DIED")
		hp = max_hp
