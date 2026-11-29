@tool
extends Node3D

@export var WEAPON_TYPE : Weapons:
	set(value):
		WEAPON_TYPE = value
		if Engine.is_editor_hint():
			load_weapon()

@onready var weapon_model : Node3D = $WeaponModel
@onready var weapon_shadow : Node3D = $WeaponShadow

func _ready() -> void:	
	load_weapon()

#Switching weapons !!MAKE BETTER LATER!!
func _input(event) -> void:
	if event.is_action_pressed("one"):
		WEAPON_TYPE = load("res://assets/melees/Crowbar/crowbar.tres")
		load_weapon()
	if event.is_action_pressed("two"):
		WEAPON_TYPE = load("res://assets/melees/Combat_Knife/combat_knife.tres")
		load_weapon()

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
