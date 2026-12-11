extends Node3D

var player_scene: PackedScene = preload("res://Player.tscn")
var enemy_scene: PackedScene = preload("res://Enemy.tscn")
var menu_scene: PackedScene = preload("res://Menu.tscn")

func _ready() -> void:
	_build_hilly_grass_terrain()
	_spawn_entities()

func get_terrain_height(x: float, z: float) -> float:
	# Плавные холмы по формуле волн
	var h1: float = sin(x * 0.14) * cos(z * 0.14) * 2.2
	var h2: float = sin((x + z) * 0.08) * 1.4
	return max(0.0, h1 + h2 + 1.0)

func _build_hilly_grass_terrain() -> void:
	var size_half: int = 35
	var step: float = 2.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var grass_light := Color(0.24, 0.58, 0.20)
	var grass_dark := Color(0.15, 0.42, 0.14)

	for x_i in range(-size_half, size_half):
		for z_i in range(-size_half, size_half):
			var x0: float = float(x_i) * step
			var z0: float = float(z_i) * step
			var x1: float = x0 + step
			var z1: float = z0 + step

			var y00: float = get_terrain_height(x0, z0)
			var y10: float = get_terrain_height(x1, z0)
			var y11: float = get_terrain_height(x1, z1)
			var y01: float = get_terrain_height(x0, z1)

			var p00 := Vector3(x0, y00, z0)
			var p10 := Vector3(x1, y10, z0)
			var p11 := Vector3(x1, y11, z1)
			var p01 := Vector3(x0, y01, z1)

			var c00: Color = grass_dark.lerp(grass_light, clamp(y00 / 3.5, 0.0, 1.0))
			var c10: Color = grass_dark.lerp(grass_light, clamp(y10 / 3.5, 0.0, 1.0))
			var c11: Color = grass_dark.lerp(grass_light, clamp(y11 / 3.5, 0.0, 1.0))
			var c01: Color = grass_dark.lerp(grass_light, clamp(y01 / 3.5, 0.0, 1.0))

			# Первый треугольник клетки
			st.set_color(c00)
			st.add_vertex(p00)
			st.set_color(c11)
			st.add_vertex(p11)
			st.set_color(c10)
			st.add_vertex(p10)

			# Второй треугольник клетки
			st.set_color(c00)
			st.add_vertex(p00)
			st.set_color(c01)
			st.add_vertex(p01)
			st.set_color(c11)
			st.add_vertex(p11)

	st.generate_normals()
	var mesh: ArrayMesh = st.commit()

	# Материал, который подхватывает цвет вершин (траву)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.9

	var terrain_mesh := MeshInstance3D.new()
	terrain_mesh.mesh = mesh
	terrain_mesh.material_override = mat
	add_child(terrain_mesh)

	# Автоматически создаём физическую коллизию по форме холмов
	terrain_mesh.create_trimesh_collision()

func _spawn_entities() -> void:
	var player: Node3D = player_scene.instantiate()
	var px: float = 0.0
	var pz: float = 6.0
	player.position = Vector3(px, get_terrain_height(px, pz) + 1.5, pz)
	add_child(player)

	var enemy: Node3D = enemy_scene.instantiate()
	var ex: float = 0.0
	var ez: float = -10.0
	enemy.position = Vector3(ex, get_terrain_height(ex, ez) + 1.5, ez)
	add_child(enemy)

	if menu_scene != null:
		var menu: Node = menu_scene.instantiate()
		add_child(menu)
