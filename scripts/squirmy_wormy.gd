extends CharacterBody2D

enum squirmyState {walk, hurt}
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var wall_detector: RayCast2D = $WallDetector

const SPEED = -10.0
const JUMP_VELOCITY = -400.0

var status: squirmyState

var direction = 1 

func _ready() -> void:
	go_to_walk_state()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	match status:
		squirmyState.walk:
			walk_state(delta)
		squirmyState.hurt:
			hurt_state(delta)
			

	move_and_slide()
	
	
func go_to_walk_state():
	status = squirmyState.walk
	anim.play("Walk")

func go_to_hurt_state():
	status = squirmyState.hurt
	anim.play("Hurt")
	hitbox.process_mode = Node.PROCESS_MODE_DISABLED
	velocity = Vector2.ZERO

func walk_state(_delta):
	velocity.x = SPEED * direction
	
	if wall_detector.is_colliding():
		scale.x *= -1 
		direction *= -1  
		

func hurt_state(_delta):
	pass 
	
func take_damage():
	go_to_hurt_state()
