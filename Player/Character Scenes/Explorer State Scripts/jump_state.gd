extends LimboState

var jump_strength_var := &"jump_strength"

var explorer: ExplorerTest
func _setup() -> void:
	explorer = agent

func _enter() -> void:
	explorer.anim_player.play("jump")
	explorer.velocity.y = -blackboard.get_var(jump_strength_var, 300)

func _update(delta: float) -> void:
	if not explorer.input.is_action_pressed("jump"):
		explorer.velocity += explorer.get_gravity() * delta
	explorer.velocity += explorer.get_gravity() * delta
	
	var direction := explorer.input.get_x_axis()
	explorer.update_facing_direction(sign(direction))
	
	explorer.x_move(direction)
	
	explorer.move_and_slide()
	
	if explorer.velocity.y >= 0:
		dispatch("falling")
	
	if explorer.input.is_action_just_pressed("jump"):
		dispatch("jumped")
