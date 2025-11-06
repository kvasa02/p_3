extends Node2D

@export var color_active: Color = Color(0.2, 0.9, 1.0, 0.25)
@export var outline_color: Color = Color(0.2, 0.9, 1.0, 0.8)
@export var outline_width: float = 2.0

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var p := get_parent()
	if p == null:
		return
	var is_active: bool = bool(p.get("scanning_active"))
	var radius: float = 0.0
	if p.has_method("get_scan_radius"):
		radius = float(p.call("get_scan_radius"))
	if not is_active or radius <= 0.0:
		return
	draw_circle(Vector2.ZERO, radius, color_active)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, int(max(16.0, radius * 0.3)), outline_color, outline_width)
