extends Node2D
## When the engineer reaches the lighthouse, the beacon lamp lights and the windmill sails speed up.

@onready var lamp: Sprite2D = $LampLit
@onready var sails: AnimatedSprite2D = $Sails


func _ready() -> void:
	# The level is a 180x320 phone-shaped scene; the project's default viewport is the landscape Cryptbound one.
	get_tree().root.content_scale_size = Vector2i(180, 320)
	if DisplayServer.get_name() != "headless":
		get_window().size = Vector2i(540, 960)
	lamp.modulate.a = 0.0
	$Hero.reached_beacon.connect(_light_beacon)


func _light_beacon() -> void:
	var t := create_tween()
	t.tween_property(lamp, "modulate:a", 1.0, 0.25)
	t.tween_property(lamp, "modulate:a", 0.75, 0.2)
	t.tween_property(lamp, "modulate:a", 1.0, 0.2)
	t.parallel().tween_property(sails, "speed_scale", 2.0, 1.2)
	t.tween_callback(_pulse)


func _pulse() -> void:
	var t := create_tween().set_loops()
	t.tween_property(lamp, "modulate:a", 0.82, 0.6)
	t.tween_property(lamp, "modulate:a", 1.0, 0.6)
