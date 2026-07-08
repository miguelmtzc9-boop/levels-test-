extends CharacterBody2D

# Movement variables
var speed = 150.0
var jump_force = -300.0
var gravity = 800.0
var crouch_speed_multiplier = 0.5
var max_fall_speed = 500.0

# State variables
var is_crouching = false
var is_jumping = false
var was_on_floor = false

func _ready():
	pass

func _physics_process(delta):
	# Handle horizontal input
	var input_x = Input.get_axis("ui_move_left", "ui_move_right")
	var current_speed = speed * (crouch_speed_multiplier if is_crouching else 1.0)
	velocity.x = input_x * current_speed
	
	# Handle jumping
	if Input.is_action_just_pressed("ui_jump") and is_on_floor():
		velocity.y = jump_force
		is_jumping = true
	
	# Handle crouching
	if Input.is_action_pressed("ui_crouch") and is_on_floor():
		if not is_crouching:
			is_crouching = true
			$CollisionShape2D.disabled = true
			$CrouchCollision.disabled = false
	else:
		if is_crouching:
			is_crouching = false
			$CollisionShape2D.disabled = false
			$CrouchCollision.disabled = true
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
		velocity.y = min(velocity.y, max_fall_speed)
	else:
		velocity.y = 0
		is_jumping = false
	
	was_on_floor = is_on_floor()
	move_and_slide()

func get_state() -> String:
	if is_crouching:
		return "crouch"
	elif not is_on_floor():
		return "air"
	elif velocity.x != 0:
		return "run"
	else:
		return "idle"
