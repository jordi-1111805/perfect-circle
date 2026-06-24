extends CharacterBody2D
const SPEED = 80
const DASH_SPEED = 350
const DASH_TIME = 0.25
const DASH_COOLDOWN_TIMER = 0.4
var is_dashing = false
var can_dash = true
var dash_timer = 0.0
var dash_cooldown = 0.0
var dash_effect_timer = 0.0
var dash_effect_interval = 0.1
var dash_color = Color(6,6,6,0.6)
@onready var animated_sprite = $AnimatedSprite2D

func _ready():
	pass

func _physics_process(delta : float) -> void:
	
	#loop besturing
	var direction_x := Input.get_axis("ui_left", "ui_right")
	if direction_x:
		if is_dashing:
			velocity.x = direction_x * DASH_SPEED
		else:
			velocity.x = direction_x * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	var direction_y := Input.get_axis("ui_up", "ui_down")
	if direction_y:
		if is_dashing:
			velocity.y = direction_y * DASH_SPEED
		else:
			velocity.y = direction_y * SPEED
	else:
		velocity.y = move_toward(velocity.y, 0, SPEED)
		
	#dash_timer
	if is_dashing:
		dash_timer -= delta
		creat_dash_effect()
		if dash_timer <= 0:
			is_dashing = false
			dash_cooldown = DASH_COOLDOWN_TIMER
	else:
		if dash_cooldown > 0:
			dash_cooldown -= delta
		else:
			can_dash = true
		
	#dash
	if Input.is_action_just_pressed("dash") and can_dash:
		is_dashing = true
		can_dash = false
		dash_timer = DASH_TIME
		print("dash")
		
	# zorgen dat speler snelheid constant blijft
	if not is_dashing:
		if velocity.length() > 0:
			velocity = velocity.normalized() * SPEED
	else:
		if velocity.length() > 0:
			velocity = velocity.normalized() * DASH_SPEED
		
	move_and_slide()
	update_animation(velocity)

func creat_dash_effect():
	dash_effect_timer -= get_physics_process_delta_time()
	
	if dash_effect_timer <= 0:
		var player_copy = $AnimatedSprite2D.duplicate()
		get_parent().add_child(player_copy)
		player_copy.global_position = global_position
		player_copy.modulate =dash_color
		#pas effect aan
		var tween = create_tween()
		
		tween.parallel().tween_property(player_copy, "modulate:a", 0.0, 0.20)  
		tween.parallel().tween_property(player_copy, "scale", Vector2(0.95, 0.95), 0.15) 
		tween.tween_callback(player_copy.queue_free)
	
		dash_effect_timer = dash_effect_interval
	
	
func update_animation(velocity: Vector2) -> void:
	if velocity.length() == 0:
		animated_sprite.animation = "idle"
		return
		
	if abs(velocity.x) > abs(velocity.y):
		if velocity.x > 0:
			animated_sprite.animation = "right"
		else:
			animated_sprite.animation = "left"
	else:
		if velocity.y > 0:
			animated_sprite.animation = "down"
		else:
			animated_sprite.animation = "up"
			
	if not animated_sprite.is_playing():
		animated_sprite.play()
