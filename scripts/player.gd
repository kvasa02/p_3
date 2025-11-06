extends CharacterBody2D

const MOVE_SPEED := 220.0
const JUMP_VELOCITY := -380.0
const GRAVITY := 900.0

# Scan settings
const SCAN_RADIUS := 200.0
const BATTERY_MAX := 100.0 # percent
const BATTERY_DRAIN_RATE := 8.0 # % per second when scanning
const BATTERY_RECHARGE_RATE := 3.0 # % per second when not scanning
const OVERHEAT_LOCKOUT := 2.0 # seconds cannot scan at 0 battery

var _battery := BATTERY_MAX
var scanning_active := false
var _overheat_timer := 0.0

# Double jump
var double_jump_enabled := false
var _jumps_left := 1
const MAX_JUMPS = 2

# Audio
@onready var _scan_hum: AudioStreamPlayer = $ScanHum
@onready var _low_beep: AudioStreamPlayer = $LowBeep
@onready var _click: AudioStreamPlayer = $Click
var _prev_ratio := 1.0

# Sprite & animation
@onready var _sprite: Sprite2D = $Sprite
@export var run_hframes: int = 2
@export var run_fps: float = 8.0
var _base_sprite_pos := Vector2.ZERO
var _facing_right := true
var _run_time := 0.0
var _frame_acc := 0.0

func _ready() -> void:
	add_to_group("player_group")
	_ensure_input_actions()
	if _sprite:
		_base_sprite_pos = _sprite.position
		_sprite.hframes = max(_sprite.hframes, run_hframes)

func set_double_jump_enabled(state: bool):
	double_jump_enabled = state

func _ensure_input_actions() -> void:
	var actions := ["move_left", "move_right", "jump", "scan", "quit", "restart"]
	for a in actions:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
	# Left: A and Left Arrow
	var ev := InputEventKey.new()
	ev.keycode = KEY_A
	InputMap.action_add_event("move_left", ev)
	ev = InputEventKey.new()
	ev.keycode = KEY_LEFT
	InputMap.action_add_event("move_left", ev)
	# Right: D and Right Arrow
	ev = InputEventKey.new()
	ev.keycode = KEY_D
	InputMap.action_add_event("move_right", ev)
	ev = InputEventKey.new()
	ev.keycode = KEY_RIGHT
	InputMap.action_add_event("move_right", ev)
	# Jump: Space
	ev = InputEventKey.new()
	ev.keycode = KEY_SPACE
	InputMap.action_add_event("jump", ev)
	# Scan: Shift and Right Mouse Button
	ev = InputEventKey.new()
	ev.keycode = KEY_SHIFT
	InputMap.action_add_event("scan", ev)
	var mev := InputEventMouseButton.new()
	mev.button_index = MOUSE_BUTTON_RIGHT
	InputMap.action_add_event("scan", mev)
	# Quit: Esc
	ev = InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	InputMap.action_add_event("quit", ev)
	# Restart: R
	ev = InputEventKey.new()
	ev.keycode = KEY_R
	InputMap.action_add_event("restart", ev)

func _physics_process(delta: float) -> void:
	# Quit / Restart
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()

	# Overheat tick
	if _overheat_timer > 0.0:
		_overheat_timer = max(0.0, _overheat_timer - delta)

	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Double jump logic
	if is_on_floor():
		_jumps_left = MAX_JUMPS if double_jump_enabled else 1

	# Horizontal input
	var input_dir := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	velocity.x = input_dir * MOVE_SPEED

	# Jump (single or double)
	if Input.is_action_just_pressed("jump") and _jumps_left > 0:
		velocity.y = JUMP_VELOCITY
		_jumps_left -= 1

	# Move
	move_and_slide()

	# Sprite facing and simple run bob + frame animation
	if _sprite:
		if abs(velocity.x) > 5.0:
			_facing_right = velocity.x >= 0.0
			_sprite.flip_h = not _facing_right
		else:
			_sprite.flip_h = not _facing_right
		# Bobbing when moving on floor
		var target_bob := 0.0
		var target_rot := 0.0
		if abs(velocity.x) > 10.0 and is_on_floor():
			_run_time += delta * (4.0 + 6.0 * clamp(abs(velocity.x) / MOVE_SPEED, 0.0, 1.0))
			_frame_acc += delta * run_fps
			_sprite.frame = int(_frame_acc) % max(1, run_hframes)
			target_bob = sin(_run_time * 6.0) * 2.0
			target_rot = sin(_run_time * 3.0) * 0.04
		else:
			_run_time = 0.0 if is_on_floor() else _run_time
			_frame_acc = 0.0
			_sprite.frame = 0
		# smooth back to base
		var new_pos := _sprite.position
		new_pos.y = lerp(new_pos.y, _base_sprite_pos.y + target_bob, 0.2)
		_sprite.position = new_pos
		_sprite.rotation = lerp(_sprite.rotation, target_rot, 0.2)

	# Scan + battery
	var wants_scan := Input.is_action_pressed("scan")
	var can_scan := _overheat_timer <= 0.0 and _battery > 0.0
	if wants_scan and can_scan:
		scanning_active = true
		_battery = max(0.0, _battery - BATTERY_DRAIN_RATE * delta)
		if _battery <= 0.0:
			_overheat_timer = OVERHEAT_LOCKOUT
			scanning_active = false
			if _click: _click.play()
	else:
		scanning_active = false
		_battery = min(BATTERY_MAX, _battery + BATTERY_RECHARGE_RATE * delta)

	# Audio: scan hum on/off
	if _scan_hum:
		if scanning_active and not _scan_hum.playing:
			_scan_hum.play()
		elif not scanning_active and _scan_hum.playing:
			_scan_hum.stop()

	# Audio: low battery warning when crossing below 15%
	var ratio := _battery / BATTERY_MAX
	if ratio <= 0.15 and _prev_ratio > 0.15:
		if _low_beep: _low_beep.play()
	_prev_ratio = ratio

func get_scan_radius() -> float:
	return SCAN_RADIUS

func get_battery_ratio() -> float:
	return _battery / BATTERY_MAX
