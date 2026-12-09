extends CharacterBody2D

enum OrcState {walk, hurt}
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var wall_detector: RayCast2D = $WallDetector

const SPEED = -60.0
const JUMP_VELOCITY = -400.0

var status: OrcState

var direction = 1 
var starting_position: Vector2
var starting_direction: int
var starting_rotation: float
var starting_hitbox_mode: Node.ProcessMode
var starting_ray_position: Vector2
func _ready() -> void:
	starting_position = global_position
	starting_direction = direction
	starting_rotation = rotation
	starting_ray_position = wall_detector.target_position
	add_to_group("Enemy")

	go_to_walk_state()

	add_to_group("Enemy")

	go_to_walk_state()
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	match status:
		OrcState.walk:
			walk_state(delta)
		OrcState.hurt:
			hurt_state(delta)
			

	move_and_slide()
	
	
func go_to_walk_state():
	status = OrcState.walk
	anim.play("Walk")

func go_to_hurt_state():
	status = OrcState.hurt
	anim.play("Hurt")
	hitbox.process_mode = Node.PROCESS_MODE_DISABLED
	velocity = Vector2.ZERO

func walk_state(_delta):
	velocity.x = SPEED * direction

	if wall_detector.is_colliding():
		direction *= -1

		wall_detector.target_position.x *= -1
		wall_detector.force_raycast_update()

		anim.flip_h = direction < 0

func hurt_state(_delta):
	pass 
	
func take_damage():
	go_to_hurt_state()

func reset_enemy():
	global_position = starting_position
	velocity = Vector2.ZERO

	direction = starting_direction

	wall_detector.target_position = starting_ray_position
	wall_detector.force_raycast_update()

	anim.flip_h = direction < 0

	hitbox.process_mode = starting_hitbox_mode

	show()
	set_physics_process(true)
	set_process(true)

	go_to_walk_state()
