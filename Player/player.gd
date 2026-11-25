class_name Player extends CharacterBody3D

var speed : float
const SPRINT_SPEED = 8.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity := 0.001

var is_crouching : bool = false

#Fov variables.
var BASE_FOV = 60
const FOV_CHANGE = 1.5

#Bullets.
var bullets = load("res://scenes/bullet.tscn")
var instance

@export var SPEED : float = 5.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25
@export var max_ammo = 120
@export var health = 100.0
@export var animation_player : AnimationPlayer
@export var CROUCH_SHAPECAST : Node3D
@export var TOGGLE_CROUCH : bool = true

@onready var head = $Head
@onready var camera = $Head/Camera3D
@onready var gun_anim = $Head/Camera3D/Wep_AK47/AnimationPlayer
@onready var gun_barrel = $Head/Camera3D/Wep_AK47/RayCast3D

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	Global.player = self
	
	#Get mouse input.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	speed = SPEED
	
	#Add crouch check shapecast collision for CharacterBody3D node.
	CROUCH_SHAPECAST.add_exception($".")

func _damage(damage: float) -> void:
	health -= damage

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")

#Camera movement.
func _unhandled_input(event):
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))

func _physics_process(delta: float) -> void:
	#Show properties on debug panel from player.
	Global.debug.add_property("Velocity", "%.2f" % velocity.length(), 2)
	Global.debug.add_property("MouseRotationX", camera.rotation.x, 3); Global.debug.add_property("MouseRotationY", head.rotation.y, 4)
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and is_crouching == false:
		velocity.y = JUMP_VELOCITY

# FOV.
	var velocity_clamped = clamp(velocity.length(), 0.5, SPRINT_SPEED * 2)
	var target_fov = BASE_FOV + (FOV_CHANGE * velocity_clamped)
	camera.fov = lerp(camera.fov, target_fov, delta * 8.0)
	
#Shooting.
	if Input.is_action_pressed("shoot"):
		if !gun_anim.is_playing():
			gun_anim.play("shoot")
			instance = bullets.instantiate()
			instance.position = gun_barrel.global_position
			instance.transform.basis = gun_barrel.global_transform.basis
			get_tree().root.add_child(instance)
	
	move_and_slide()

func update_gravity(delta) -> void:
	velocity.y -= gravity * delta

func update_input(speed: float, acceleration: float, deceleration: float,) -> void:
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = lerp(velocity.x, direction.x * speed, acceleration)
		velocity.z = lerp(velocity.z, direction.z * speed, acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration)
		velocity.z = move_toward(velocity.z, 0.0, deceleration)

func update_velocity() -> void:
	move_and_slide()
