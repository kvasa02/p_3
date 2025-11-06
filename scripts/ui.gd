extends CanvasLayer

func _process(_delta: float) -> void:
	var player: Node = get_tree().get_first_node_in_group("player_group")
	if player and player.has_method("get_battery_ratio"):
		var ratio: float = float(player.call("get_battery_ratio"))
		var fill_right: float = clamp(ratio, 0.0, 1.0)
		$Cooldown.anchor_left = 0.02
		$Cooldown.anchor_top = 0.02
		$Cooldown.anchor_right = 0.32
		$Cooldown.anchor_bottom = 0.06
		$Cooldown/Fill.anchor_right = fill_right
		var low := ratio <= 0.15
		$Cooldown/Fill.color = Color(1, 0.25, 0.25, 0.95) if low else Color(0.2, 0.8, 1, 0.9)
