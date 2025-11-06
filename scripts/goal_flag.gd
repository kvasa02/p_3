extends Area2D

signal reached

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player_group"):
		var snd := $FinishSound if has_node("FinishSound") else null
		if snd:
			snd.play()
		await get_tree().create_timer(0.4).timeout
		emit_signal("reached")
