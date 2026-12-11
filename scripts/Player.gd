extends CharacterBody2D

const MOVE_SPEED := 148.0
const JUMP_VELOCITY := -320.0
const GRAVITY := 880.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
var is_attacking: bool = false

func _ready() -> void:
	anim.animation_finished.connect(_on_animation_finished)
	anim.play("walk")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("attack") and not is_attacking:
		is_attacking = true
		anim.play("attack")

	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		velocity.x = dir * MOVE_SPEED
		anim.flip_h = dir < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * 12.0 * delta)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	move_and_slide()
	_update_animation(dir)

func _update_animation(dir: float) -> void:
	if is_attacking:
		return
	if not is_on_floor():
		if anim.animation != "jump":
			anim.play("jump")
	elif absf(dir) > 0.1:
		if anim.animation != "walk":
			anim.play("walk")
	else:
		anim.play("walk")
		anim.frame = 0
		anim.pause()

func _on_animation_finished() -> void:
	if anim.animation == "attack":
		is_attacking = false
