extends CharacterBody2D

const MOVE_SPEED := 52.0
const JUMP_VELOCITY := -230.0
const GRAVITY := 460.0

@export var auto_demo: bool = true

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
var _t: float = 0.0
var _jumped_step: bool = false
var _jumped_bridge: bool = false

func _ready() -> void:
	anim.play("idle")

func _physics_process(delta: float) -> void:
	_t += delta
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var dir := 0.0
	var want_jump := false

	if auto_demo:
		# Choreographed level traversal:
		# 0.0-0.6s idle on lower ledge -> walk left & jump onto stepping stone -> jump up onto middle bridge -> stand beside chest!
		if _t < 0.6:
			dir = 0.0
		elif not _jumped_step:
			dir = -1.0
			if position.x <= 122.0 and is_on_floor():
				want_jump = true
				_jumped_step = true
		elif not _jumped_bridge:
			# Land on stepping stone (y ~ 183), settle briefly, then leap onto the middle bridge (y ~ 138)
			if position.x > 96.0:
				dir = -0.75
			elif is_on_floor() and position.y < 196.0 and _t > 1.75:
				dir = -0.35
				want_jump = true
				_jumped_bridge = true
		else:
			# On middle bridge: walk smoothly up beside the treasure chest (x=76) and hold idle
			if position.y < 150.0 and position.x > 78.0:
				dir = -0.65
			else:
				dir = 0.0
	else:
		dir = Input.get_axis("move_left", "move_right")
		want_jump = Input.is_action_just_pressed("jump")

	if dir != 0.0:
		velocity.x = dir * MOVE_SPEED
		anim.flip_h = dir > 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * 14.0 * delta)

	if want_jump and is_on_floor():
		velocity.y = JUMP_VELOCITY

	move_and_slide()
	_update_anim(dir)

func _update_anim(dir: float) -> void:
	if not is_on_floor():
		if anim.animation != "jump":
			anim.play("jump")
	elif absf(dir) > 0.1:
		if anim.animation != "walk":
			anim.play("walk")
	else:
		if anim.animation != "idle":
			anim.play("idle")
