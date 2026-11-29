class_name JumpingPlayerState extends PlayerMovementState

@export var SPEED : float = 5.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25
@export var JUMP_VELOCITY : float = 4.5
@export_range(0.5, 1.0, 0.01) var INPUT_MULTIPLIER : float = 0.85

func enter()-> void:
	PLAYER.velocity.y += JUMP_VELOCITY
	ANIMATION.play("jumpStart")

func update(delta)-> void:
	PLAYER.update_gravity(delta)
	PLAYER.update_input(SPEED * INPUT_MULTIPLIER, ACCELERATION, DECELERATION)#Controls if player can control mid-air
	PLAYER.update_velocity()
	
	if PLAYER.is_on_floor():
		ANIMATION.play("jumpEnd")
		transition.emit("IdlePlayerState")
	
	if PLAYER.velocity.y < -4.5 and !PLAYER.is_on_floor():
		transition.emit("FallingPlayerState")
