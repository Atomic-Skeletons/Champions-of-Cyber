extends LimboState


var explorer: ExplorerTest
func _setup() -> void:
	explorer = agent

func _enter() -> void:
	explorer.anim_player.play("attack")
	await explorer.anim_player.animation_finished
	if explorer.anim_player.current_animation == "attack":
		explorer.start_mega_laser()
		explorer.anim_player.play("hold_attack")

func _exit() -> void:
	pass

func _update(delta: float) -> void:
	if not explorer.is_on_floor():
		explorer.velocity += explorer.get_gravity() * delta / 2
	explorer.velocity.x = move_toward(explorer.velocity.x, 0, explorer.move_speed)
	
	explorer.move_and_slide()
	
	if not explorer.input.is_action_pressed("special"):
		dispatch("charge end")
