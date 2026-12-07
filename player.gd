extends CharacterBody2D

enum PlayerState {
	idle,
	walk,
	jump,
	landed,
	blocking,
	hurt
}

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

@export var max_speed = 100.0
const JUMP_VELOCITY = -300.0
 
var jump_count = 0
@export var max_jump_count = 2
var direction = 0
var status: PlayerState
var is_dead = false

		
func respawn():
	if CheckpointManager.has_checkpoint:
		global_position = CheckpointManager.last_checkpoint

	# Reset all enemies
	for enemy in get_tree().get_nodes_in_group("Enemy"):
		if enemy.has_method("reset_enemy"):
			enemy.reset_enemy()

	velocity = Vector2.ZERO
	jump_count = 0
	is_dead = false

	set_physics_process(true)
	go_to_idle_state()
func die():
	if is_dead:
		return

	is_dead = true
	set_physics_process(false)
	velocity = Vector2.ZERO
	anim.play("hurt")

	await get_tree().create_timer(1.0).timeout

	respawn()
func _ready() -> void:
	go_to_idle_state()

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	match status:
		PlayerState.idle:
			idle_state(delta)
		PlayerState.walk:
			walk_state(delta)
		PlayerState.jump:
			jump_state(delta)
		PlayerState.landed:
			landed_state(delta)
		PlayerState.blocking:
			blocking_state(delta)
		PlayerState.hurt:
			hurt_state(delta)
	move_and_slide()

func go_to_idle_state():
	status = PlayerState.idle
	anim.play("idle")
	
func go_to_walk_state():
	status = PlayerState.walk
	anim.play("walk")

func go_to_jump_state():
	status = PlayerState.jump
	anim.play("jump")
	velocity.y = JUMP_VELOCITY
	jump_count += 1
	
func go_to_landed_state():
	status = PlayerState.landed
	anim.play("landed")

func go_to_hurt_state():
	status = PlayerState.hurt
	anim.play("hurt")
	velocity = Vector2.ZERO
func go_to_blocking_state():
	status = PlayerState.blocking
	anim.play("blocking")
	collision_shape.shape.radius = 5
	collision_shape.shape.height = 10
	collision_shape.position.y = 3
	
func exit_from_blocking_state():
	collision_shape.shape.radius = 6
	collision_shape.shape.height = 16
	collision_shape.position.y = 0
func idle_state(delta):
	move(delta)
	if velocity.x != 0:
		go_to_walk_state()
		return
		
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return
		
		
	if Input.is_action_just_pressed("blocking"):
		go_to_blocking_state()
		return
func walk_state(delta):
	move(delta)
	if velocity.x == 0:
		go_to_idle_state()
		return
		
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return
		
	if !is_on_floor():
		jump_count += 1
		go_to_landed_state()
		return
	
	
func jump_state(delta):
	move(delta)
	
	if Input.is_action_just_pressed("jump") && can_jump():
		go_to_jump_state()
		return
	
	if velocity.y > 0:
		go_to_landed_state()
		return
		
func landed_state(delta):
	move(delta)
	
	if Input.is_action_just_pressed("jump") && can_jump():
		go_to_jump_state()
		return
	
	
	if is_on_floor():
		jump_count = 0
		if velocity.x == 0:
			go_to_idle_state()
		else:
			go_to_walk_state()
		return

func hurt_state(_delta):
	pass
func blocking_state(_delta):
	update_direction()
	if Input.is_action_just_released("blocking"):
		exit_from_blocking_state()
		go_to_idle_state()
		return 

func move(_delta):
	update_direction()
	velocity.x = direction * max_speed
	
func update_direction():
	direction = Input.get_axis("left", "right")
	
	if direction < 0:
		anim.flip_h = true
	elif direction > 0:
		anim.flip_h = false

func can_jump() -> bool:
	return jump_count < max_jump_count


func _on_hitbox_area_entered(area: Area2D) -> void:
	var enemy = area.get_parent()

	if not enemy.is_in_group("Enemy"):
		return

	if is_dead:
		return

	if velocity.y > 0:
		enemy.take_damage()
		go_to_jump_state()
	else:
		die()
