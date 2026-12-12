extends LimboState

var explorer: ExplorerTest
func _setup() -> void:
	explorer = agent

func _enter() -> void:
	explorer.anim_player.play("idle")

func _update(_delta: float) -> void:
		# horizontal movement input and animation changes
	var direction := explorer.input.get_x_axis()
	explorer.update_facing_direction(sign(direction))
	
	if direction and explorer.velocity.x:
		explorer.anim_player.play("walk")
	else:
		explorer.anim_player.play("idle")
	
	# set the player's velocity
	explorer.x_move(direction)
	
	# actually move the player
	explorer.move_and_slide()
	
	# if they are not on the floor, then enter fall state
	if not explorer.is_on_floor():
		dispatch("falling")
	
	# if they pressed the jump button, enter the jump state
	if explorer.input.is_action_just_pressed("jump"):
		dispatch("jumped")
	
	if explorer.input.is_action_just_pressed("special"):
		dispatch("start charge")
