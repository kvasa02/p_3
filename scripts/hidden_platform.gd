extends StaticBody2D

@export var reveal_color: Color = Color(1, 0.6, 0.2, 1)
@export var hidden_color: Color = Color(1, 0.6, 0.2, 0.0)
@export var fade_speed: float = 10.0
@export var collision_alpha_threshold: float = 0.2

var _target_alpha := 0.0
var _current_alpha := 0.0

func _ready() -> void:
	add_to_group("scannable")
	_set_alpha(0.0)
	$CollisionShape2D.disabled = true
	visible = false

func _process(delta: float) -> void:
	var player: Node = get_tree().get_first_node_in_group("player_group")
	var in_range: bool = false
	if player:
		var active: bool = bool(player.get("scanning_active"))
		var radius: float = 0.0
		if player.has_method("get_scan_radius"):
			radius = float(player.call("get_scan_radius"))
		if active and radius > 0.0:
			var p2d := player as Node2D
			var cs := $CollisionShape2D as CollisionShape2D
			var rect_shape := cs.shape as RectangleShape2D
			if p2d and cs and rect_shape:
				var rect_center: Vector2 = cs.global_position
				var rect_half: Vector2 = rect_shape.size * cs.global_scale * 0.5
				var dx: float = abs(p2d.global_position.x - rect_center.x) - rect_half.x
				var dy: float = abs(p2d.global_position.y - rect_center.y) - rect_half.y
				dx = max(dx, 0.0)
				dy = max(dy, 0.0)
				var edge_dist: float = sqrt(dx * dx + dy * dy)
				in_range = edge_dist <= radius

	# Only visible while scanning and inside radius
	_target_alpha = 1.0 if in_range else 0.0
	visible = in_range

	# Smooth fade for visuals
	_current_alpha = lerp(_current_alpha, _target_alpha, clamp(fade_speed * delta, 0.0, 1.0))
	_apply_visual_alpha(_current_alpha)

	# Collision toggles immediately based on in_range
	$CollisionShape2D.disabled = not in_range

func _apply_visual_alpha(a: float) -> void:
	var poly := $Polygon2D
	if not poly:
		return
	var c := reveal_color if a > 0.01 else hidden_color
	poly.color = Color(c.r, c.g, c.b, a)

func _set_alpha(a: float) -> void:
	_current_alpha = a
	_apply_visual_alpha(a)
