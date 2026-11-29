@tool
extends Node3D

@export var WEAPON_TYPE : Weapons:
	set(value):
		WEAPON_TYPE = value
		if Engine.is_editor_hint():
			load_weapon()

@onready var weapon_model : Node3D = $WeaponModel
@onready var weapon_shadow : Node3D = $WeaponShadow

var mouse_movement : Vector2

func _ready() -> void:
	await owner.ready
	load_weapon()

#Switching weapons !!MAKE BETTER LATER!!
func _input(event) -> void:
	if event.is_action_pressed("one"):
		WEAPON_TYPE = load("res://assets/melees/Crowbar/crowbar.tres")
		load_weapon()
	if event.is_action_pressed("two"):
		WEAPON_TYPE = load("res://assets/melees/Combat_Knife/combat_knife.tres")
		load_weapon()
	if event is InputEventMouseMotion:
		mouse_movement = event.relative

func load_weapon() -> void:
	if WEAPON_TYPE == null:
		return

	for child in weapon_model.get_children():
		child.queue_free()

	if WEAPON_TYPE.model_scene:
		weapon_model.add_child(
			WEAPON_TYPE.model_scene.instantiate()
		)
	
	if WEAPON_TYPE.model_scene: #Set weapon mesh
		weapon_model.add_child(WEAPON_TYPE.model_scene.instantiate()) #Set weapon mesh
	position = WEAPON_TYPE.position #Set weapon position
	rotation_degrees = WEAPON_TYPE.rotation #Set weapon rotation
	weapon_shadow.visible = WEAPON_TYPE.shadow #Turn shadow on/off

func sway_weapon(delta) -> void:
	#Clamp mouse movement
	mouse_movement = mouse_movement.clamp(WEAPON_TYPE.sway_min, WEAPON_TYPE.sway_max)
	#Lerp weapon position based on mouse movement
	position.x = lerp(position.x, WEAPON_TYPE.position.x - (mouse_movement.x * WEAPON_TYPE.sway_amount_position) * delta, WEAPON_TYPE.sway_speed_position)
	position.y = lerp(position.y, WEAPON_TYPE.position.y + (mouse_movement.y * WEAPON_TYPE.sway_amount_position) * delta, WEAPON_TYPE.sway_speed_position)
	#Lerp weapon rotation based on mouse movement
	rotation_degrees.x = lerp(rotation_degrees.x, WEAPON_TYPE.rotation.x - (mouse_movement.y * WEAPON_TYPE.sway_amount_rotation) * delta, WEAPON_TYPE.sway_speed_rotation)
	rotation_degrees.y = lerp(rotation_degrees.y, WEAPON_TYPE.rotation.x + (mouse_movement.x * WEAPON_TYPE.sway_amount_rotation) * delta, WEAPON_TYPE.sway_speed_rotation)

func _physics_process(delta: float) -> void:
	sway_weapon(delta)
