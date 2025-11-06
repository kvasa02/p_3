extends Node

@export var volume_db: float = -8.0
var _player: AudioStreamPlayer

func _ready() -> void:
	# Ensure single instance behavior if accidentally added twice
	for c in get_tree().get_root().get_children():
		if c != self and c is Node and c.name == name:
			queue_free()
			return
	_player = AudioStreamPlayer.new()
	add_child(_player)
	_player.bus = "Master"
	_player.volume_db = volume_db
	var s := load("res://assets/background.mp3")
	if s:
		_player.stream = s
		_player.finished.connect(_on_finished)
		_player.play()

func _on_finished() -> void:
	# Simple looping for formats without built-in loop points
	if _player and _player.stream:
		_player.play()
