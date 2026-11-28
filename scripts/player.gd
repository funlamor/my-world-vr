# My World VR -- плавный полёт в покое и настоящая ходьба в VR.
# Всё, что нужно на старте: земля под ногами, небо, руки и возможность идти.
extends XROrigin3D

@export var walk_speed := 2.2          # м/с
@export var snap_turn := true          # поворот рывками (иначе укачивает)
@export var snap_angle := 30.0         # градусов за рывок
@export var deadzone := 0.25

var camera: XRCamera3D
var left_hand: XRController3D
var right_hand: XRController3D
var headset_up := false
var _turn_ready := true
var _hud: Label

func _ready() -> void:
	camera = get_node_or_null("XRCamera3D")
	left_hand = get_node_or_null("LeftHand")
	right_hand = get_node_or_null("RightHand")
	_hud = get_node_or_null("../UI/Hint")
	var xr := XRServer.find_interface("OpenXR")
	if xr and xr.is_initialized():
		# на Quest это включает реальный стерео-рендер и 72-90 Гц
		get_viewport().use_xr = true
		headset_up = true
		print("OpenXR: шлем найден, стерео включено")
	else:
		print("OpenXR: шлема нет — обычный экран, работают WASD и мышь")
	if _hud:
		_hud.text = "ШЛЕМ НАЙДЕН — иди левым стиком" if headset_up else "ШЛЕМА НЕТ — WASD и мышь"

func _physics_process(delta: float) -> void:
	if headset_up:
		_vr_move(delta)
	else:
		_flat_move(delta)

# ------------------------------------------------------------------ VR
func _vr_move(delta: float) -> void:
	if left_hand == null:
		return
	var stick := left_hand.get_vector2("primary")
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	# движение относительно того, куда смотрит голова
	var head_fwd := forward
	if camera:
		head_fwd = -camera.global_transform.basis.z
		head_fwd.y = 0.0
		head_fwd = head_fwd.normalized()
	var head_right := head_fwd.cross(Vector3.UP).normalized()

	var dir := Vector3.ZERO
	if stick.length() > deadzone:
		dir = (head_fwd * -stick.y + head_right * stick.x).normalized()
		global_position += dir * walk_speed * delta

	# поворот рывками правым стиком: так меньше укачивает
	if right_hand:
		var tx := right_hand.get_vector2("primary").x
		if absf(tx) > 0.7 and _turn_ready:
			_turn_ready = false
			rotate_y(deg_to_rad(-snap_angle if tx > 0.0 else snap_angle))
		elif absf(tx) < 0.3:
			_turn_ready = true

# ------------------------------------------------- на обычном мониторе
func _flat_move(delta: float) -> void:
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir -= global_transform.basis.z
	if Input.is_key_pressed(KEY_S): dir += global_transform.basis.z
	if Input.is_key_pressed(KEY_A): dir -= global_transform.basis.x
	if Input.is_key_pressed(KEY_D): dir += global_transform.basis.x
	dir.y = 0.0
	if dir.length() > 0.01:
		global_position += dir.normalized() * walk_speed * delta

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		rotate_y(-event.relative.x * 0.004)
		if camera:
			camera.rotation.x = clampf(camera.rotation.x - event.relative.y * 0.004, -1.2, 1.2)
