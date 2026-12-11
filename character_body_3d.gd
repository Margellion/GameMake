extends CharacterBody3D

@export var max_hp: int = 100
@export var chase_speed: float = 4.2
@export var attack_range: float = 2.1
@export var damage: int = 15
@export var gravity: float = 20.0

var hp: int = 100
var is_attacking: bool = false
var is_stunned: bool = false
var player: Node3D = null

func _ready() -> void:
	hp = max_hp
	_build_enemy()

func _build_enemy() -> void:
	var col := CollisionShape3D.new()
	col.shape = CapsuleShape3D.new()
	add_child(col)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.78, 0.18, 0.18)

	var mesh := MeshInstance3D.new()
	mesh.mesh = CapsuleMesh.new()
	mesh.material_override = mat
	add_child(mesh)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
		move_and_slide()
		return

	if is_stunned or is_attacking:
		velocity.x = move_toward(velocity.x, 0.0, chase_speed * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, chase_speed * 2.0)
		move_and_slide()
		return

	var to_player: Vector3 = player.global_position - global_position
	to_player.y = 0.0
	var dist: float = to_player.length()

	var look_target := Vector3(player.global_position.x, global_position.y, player.global_position.z)
	if global_position.distance_squared_to(look_target) > 0.01:
		look_at(look_target, Vector3.UP)

	if dist > attack_range:
		var dir: Vector3 = to_player.normalized()
		velocity.x = dir.x * chase_speed
		velocity.z = dir.z * chase_speed
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		_perform_attack()

	move_and_slide()

func _perform_attack() -> void:
	is_attacking = true
	await get_tree().create_timer(0.6).timeout
	if player != null and is_instance_valid(player):
		if global_position.distance_to(player.global_position) <= attack_range + 0.9:
			if player.has_method("take_damage"):
				player.take_damage(damage)
	await get_tree().create_timer(0.7).timeout
	is_attacking = false

func take_damage(amount: int) -> void:
	hp -= amount
	print("Враг получил урона: ", amount, " | Осталось HP: ", hp)
	_flash_hit()
	if hp <= 0:
		print("Враг повержен!")
		queue_free()

func _flash_hit() -> void:
	is_stunned = true
	scale = Vector3(1.18, 0.82, 1.18)
	await get_tree().create_timer(0.15).timeout
	scale = Vector3(1.0, 1.0, 1.0)
	is_stunned = false
