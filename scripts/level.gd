extends Node2D

@export var next_scene: String = ""

@onready var player := $Player
var spawn_position := Vector2.ZERO

func _ready() -> void:
	if player:
		spawn_position = player.global_position
		if "Level2" in get_name() or "Level3" in get_name():
			if player.has_method("set_double_jump_enabled"):
				player.set_double_jump_enabled(true)
		else:
			if player.has_method("set_double_jump_enabled"):
				player.set_double_jump_enabled(false)
	var flag := $Goal as Area2D
	if flag and flag.has_signal("reached"):
		flag.connect("reached", Callable(self, "_on_goal_reached"))
	elif flag:
		# Fallback: body_entered if older goal area exists
		flag.body_entered.connect(_on_goal_body_entered)

func _process(_delta: float) -> void:
	if player and player.global_position.y > 400:
		_respawn()

func _respawn() -> void:
	player.velocity = Vector2.ZERO
	player.global_position = spawn_position

func _on_goal_body_entered(body: Node) -> void:
	if body == player:
		_on_goal_reached()

func _on_goal_reached() -> void:
	if next_scene.strip_edges() != "":
		get_tree().call_deferred("change_scene_to_file", next_scene)
	else:
		get_tree().call_deferred("reload_current_scene")
