class_name StateMachine

extends Node

@export var CURRENT_STATE : State
var states: Dictionary = {}

func _ready():
	for child in get_children():
		if child is State:
			states[child.name] = child
			child.transition.connect(on_child_transition)
		else:
			push_warning("State machine contains incompatible child node")
			
	await owner.ready
	if CURRENT_STATE == null:
		CURRENT_STATE = $IdlePlayerState
	CURRENT_STATE.enter()

func _process(delta):
	CURRENT_STATE.update(delta)
	Global.debug.add_property("Current State", CURRENT_STATE.name, 1)

func _physics_process(delta):
	CURRENT_STATE.physics_update(delta)

func on_child_transition(new_state_name: StringName) -> void:
	var new_state = states.get(new_state_name)
	if new_state != null:
		if new_state != CURRENT_STATE:
			CURRENT_STATE.exit()
			CURRENT_STATE = new_state
			new_state.enter()
	else:
		push_warning("State does not exist")
