extends Area3D

@export var speed: float = 25.0
@export var damage: int = 20
@export var lifetime: float = 3.0

func _ready() -> void:
	# Вот эта строчка сама всё подключает, вкладка Node больше не нужна!
	body_entered.connect(_on_body_entered)
	
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position -= transform.basis.z * speed * delta

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		return
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
