
extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection: Area2D = $DetectionArea
@onready var head_area: Area2D = $HeadArea
@onready var body_hitbox: Area2D = $BodyHitbox

@export var swim_speed: float = 60.0
@export var chase_speed: float = 80.0
@export var swim_distance: float = 60.0
@export var attack_distance: float = 35.0
@onready var wall_ray: RayCast2D = $WallRay
var player: CharacterBody2D = null
var start_position: Vector2
var start_direction: float
var start_ray_position: Vector2
var direction: float = -1.0
var defeated: bool = false
var is_attacking: bool = false

func _ready() -> void:
	start_position = global_position
	start_direction = direction
	start_ray_position = wall_ray.target_position

	add_to_group("Enemy")

	detection.body_entered.connect(_on_detection_body_entered)
	detection.body_exited.connect(_on_detection_body_exited)

	anim.play("swim")


func _physics_process(_delta: float) -> void:
	if defeated:
		return

	velocity.y = 0

	if player != null:
		chase_player()
	else:
		swim()

	move_and_slide()


func swim() -> void:
	if wall_ray.is_colliding():
		direction *= -1

		# Move the ray to the opposite direction
		wall_ray.target_position.x = abs(wall_ray.target_position.x) * direction
		wall_ray.force_raycast_update()

	velocity.x = direction * swim_speed

	anim.play("swim")
	anim.flip_h = direction > 0


func chase_player() -> void:
	var distance = player.global_position.x - global_position.x
	direction = sign(distance)

	velocity.x = direction * chase_speed
	anim.flip_h = direction > 0

	if abs(distance) <= attack_distance:
		attack()
	else:
		if anim.animation != "swim":
			anim.play("swim")
func attack() -> void:
	if is_attacking or defeated:
		return

	is_attacking = true
	velocity.x = 0

	anim.play("attack")
	await anim.animation_finished

	is_attacking = false

	if not defeated and player != null:
		chase_player()
func _on_detection_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		player = body


func _on_detection_body_exited(body: Node2D) -> void:
	if body == player:
		player = null


func take_damage() -> void:
	if defeated:
		return

	defeated = true
	player = null

	velocity = Vector2.ZERO

	detection.set_deferred("monitoring", false)
	head_area.set_deferred("monitoring", false)
	body_hitbox.set_deferred("monitoring", false)

	head_area.set_deferred("monitorable", false)
	body_hitbox.set_deferred("monitorable", false)

	anim.play("hurt")
	await anim.animation_finished

	hide()
	set_physics_process(false)

func reset_enemy() -> void:
	defeated = false
	is_attacking = false

	global_position = start_position
	direction = start_direction
	velocity = Vector2.ZERO
	player = null

	wall_ray.target_position = start_ray_position
	wall_ray.force_raycast_update()

	show()
	set_physics_process(true)

	detection.set_deferred("monitoring", true)
	head_area.set_deferred("monitoring", true)
	body_hitbox.set_deferred("monitoring", true)

	head_area.set_deferred("monitorable", true)
	body_hitbox.set_deferred("monitorable", true)

	anim.play("swim")
