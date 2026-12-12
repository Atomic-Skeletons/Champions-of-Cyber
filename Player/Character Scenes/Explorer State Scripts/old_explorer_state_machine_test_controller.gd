class_name ExplorerTest extends Character


signal shot_laser_bullet()
signal laser_beam_started()
signal laser_beam_ended()
signal started_charging()
signal stopped_charging()

@onready var hsm: LimboHSM = $"Character States"

## States
@onready var grounded: LimboState = $"Character States/Grounded"
@onready var jump: LimboState = $"Character States/Jump"
@onready var fall: LimboState = $"Character States/Fall"
@onready var charge_laser: LimboState = $"Character States/Charge Laser"
@onready var laser_bullet_attack: LimboState = $"Character States/Laser Bullet Attack"
@onready var hitstun: LimboState = $"Character States/Hitstun"
@onready var knockback: LimboState = $"Character States/Knockback"


@onready var fliproot: Node2D = $Fliproot
@onready var anim_player: AnimationPlayer = %AnimationPlayer

var move_speed = 100

func _ready() -> void:
	_initialize_state_machine()

func _initialize_state_machine():
	# Define state transitions
	# entering hitstun and knockback transitions
	hsm.add_transition(hsm.ANYSTATE, hitstun, "hitstun")
	hsm.add_transition(hsm.ANYSTATE, knockback, "knockback")
	hsm.add_transition(knockback, grounded, "recover")
	
	# movement transitions
	hsm.add_transition(grounded, fall, "falling")
	hsm.add_transition(jump, fall, "falling")
	hsm.add_transition(fall, grounded, "landed")
	hsm.add_transition(jump, grounded, "landed")
	hsm.add_transition(grounded, jump, "jumped")
	hsm.add_transition(fall, jump, "jumped")
	hsm.add_transition(jump, jump, "jumped")
	
	# attack transitions
	hsm.add_transition(grounded, charge_laser, "start charge")
	hsm.add_transition(charge_laser, grounded, "charge end")
	
	# Setup State Machine
	hsm.initial_state = grounded
	hsm.initialize(self)
	hsm.set_active(true)

func x_move(direction: float):
	if direction:
		var speed = move_speed
		
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)

func update_facing_direction(dir: int):
	if dir != 0 and dir != facing_dir:
		facing_dir = sign(dir)
	fliproot.scale.x = sign(facing_dir)
	#laser_hitbox.knockback_flipped = facing_dir == -1 if true else false


@onready var laser_start_point: Marker2D = %"Laser Start Point"
@onready var laser_raycast: RayCast2D = %"Laser Raycast"
@onready var laser_line: Line2D = %"Laser Line"
@onready var laser_hitbox: Hitbox = %"Laser Hitbox"
@onready var laser_pieces: Node2D = $"Fliproot/Laser Pieces"
@onready var start_marker: Marker2D = %"Start Marker"
@onready var end_marker: Marker2D = %"End Marker"
@onready var laser_collision_polygon: CollisionPolygon2D = %"Laser Collision Polygon"
@onready var laser_end: AnimatedSprite2D = %"Laser End"
@onready var mega_laser_shake: PhantomCameraNoiseEmitter2D = $"Mega Laser Shake"

func start_mega_laser():
	#if in_attack_cooldown():
		#return
	anim_player.play("hold_attack")
	stopped_charging.emit()
	laser_beam_started.emit()
	can_tag = false
	laser_pieces.show()
	laser_line.show()
	laser_collision_polygon.disabled = false
	mega_laser_shake.emit()

func end_mega_laser():
	laser_beam_ended.emit()
	can_tag = true
	laser_pieces.hide()
	laser_line.hide()
	laser_collision_polygon.set_deferred("disabled", true)
	mega_laser_shake.stop(true)
	
	#attack_cooldown_timer.start()

func update_mega_laser(delta: float):
	var mega_laser_meter_use = 0#laser_meter_use_per_sec * delta
	# if they don't have enough meter, then end the mega laser
	if not attack_metter_component.can_use_metter(mega_laser_meter_use):
		end_mega_laser()
		return
	
	attack_metter_component.use_metter(mega_laser_meter_use)
	# base point if there is no collision
	var collision_point := laser_raycast.global_position + laser_raycast.target_position * facing_dir
	# force raycast to update collision
	laser_raycast.force_raycast_update()
	if laser_raycast.is_colliding():
		collision_point = laser_raycast.get_collision_point()
	
	end_marker.position = fliproot.to_local(collision_point)
	
	laser_line.clear_points()
	
	# add the start and end points to the line
	laser_line.add_point(laser_line.to_local(start_marker.to_global(Vector2.ZERO)))
	laser_line.add_point(laser_line.to_local(end_marker.to_global(Vector2.ZERO)))
	
	
	var end_point = collision_point
	#end_point.x += 1
	var width := laser_line.width/2
	
	
	var top_left = laser_collision_polygon.to_local(laser_start_point.global_position + Vector2(0, -width))
	var top_right = end_point + Vector2(0, -width)
	var bottom_right = end_point + Vector2(0, width)
	var bottom_left = laser_collision_polygon.to_local(laser_start_point.global_position + Vector2(0, width))
	
	laser_collision_polygon.polygon = [top_left, top_right, bottom_right, bottom_left]


func _on_health_component_knockback(vector: Vector2) -> void:
	hsm.dispatch("knockback", vector)


func _on_health_component_damaged(_amount: Variant, hitstun_duration: Variant, hitstop_duration: Variant) -> void:
	pass # Replace with function body.


func _on_health_component_hit(_amount: Variant, knockback_vector: Variant, knockback_duration: Variant, hitstop_duration: Variant) -> void:
	if hitstop_duration:
		hsm.dispatch("hitstun", [
			hitstop_duration,
			[knockback_vector, knockback_duration]
		])
	
