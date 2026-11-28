# Рука в VR: кисть + предплечье из простых форм.
# Пока контроллеров нет (или мы на мониторе) — рука стоит перед глазами.
extends XRController3D

@export var is_left := false
@export var visible_on_flat_screen := true

func _ready() -> void:
	_build_hand()
	set_process(true)

func _build_hand() -> void:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.62, 0.45, 0.36)
	skin.roughness = 0.95
	skin.metallic_specular = 0.25

	var sleeve := StandardMaterial3D.new()
	sleeve.albedo_color = Color(0.28, 0.42, 0.62) if is_left else Color(0.62, 0.32, 0.30)
	sleeve.roughness = 0.95

	# предплечье
	var forearm := MeshInstance3D.new()
	var cap := CylinderMesh.new()
	cap.top_radius = 0.035
	cap.bottom_radius = 0.045
	cap.height = 0.26
	forearm.mesh = cap
	forearm.material_override = sleeve
	forearm.rotation_degrees = Vector3(90, 0, 0)
	forearm.position = Vector3(0, 0, -0.16)
	add_child(forearm)

	# ладонь
	var palm := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.085, 0.035, 0.10)
	palm.mesh = box
	palm.material_override = skin
	palm.position = Vector3(0, 0, -0.005)
	add_child(palm)

	# четыре пальца
	for i in 4:
		var finger := MeshInstance3D.new()
		var fb := BoxMesh.new()
		fb.size = Vector3(0.018, 0.024, 0.075 - absf(i - 1.5) * 0.012)
		finger.mesh = fb
		finger.material_override = skin
		finger.position = Vector3(-0.03 + i * 0.02, 0, -0.09)
		add_child(finger)

	# большой палец
	var thumb := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(0.024, 0.024, 0.06)
	thumb.mesh = tb
	thumb.material_override = skin
	thumb.position = Vector3(0.05 if is_left else -0.05, 0, -0.02)
	thumb.rotation_degrees = Vector3(0, 35 * (1 if is_left else -1), 0)
	add_child(thumb)

	# подсветка на запястье: видно, какая рука
	var led := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.012
	sphere.height = 0.024
	led.mesh = sphere
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.4, 0.8, 1.0) if is_left else Color(1.0, 0.65, 0.3)
	glow.emission_enabled = true
	glow.emission = glow.albedo_color
	glow.emission_energy_multiplier = 2.0
	led.material_override = glow
	led.position = Vector3(0, 0.03, -0.24)
	add_child(led)
