extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -450.0
const GRAVITY = ProjectSettings.get_setting("physics/2d/default_gravity").to_float()

var is_on_ground = false
var can_double_jump = true
var has_double_jumped = false
var coins_collected = 0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _physics_process(delta: float) -> void:
    is_on_ground = is_on_floor()
    
    if is_on_ground:
        has_double_jumped = false
        can_double_jump = true
    
    var velocity = velocity
    velocity.y += GRAVITY * delta
    
    var input_direction = Input.get_axis("ui_left", "ui_right")
    if input_direction != 0:
        velocity.x = lerp(velocity.x, input_direction * SPEED, 0.2)
        sprite.flip_h = input_direction < 0
    else:
        velocity.x = lerp(velocity.x, 0, 0.2)
    
    if Input.is_action_just_pressed("ui_up"):
        if is_on_ground:
            velocity.y = JUMP_VELOCITY
            has_double_jumped = false
            can_double_jump = true
            _trigger_jump_effect()
        elif can_double_jump and not has_double_jumped:
            velocity.y = JUMP_VELOCITY * 0.85
            has_double_jumped = true
            can_double_jump = false
            _trigger_jump_effect()
    
    if velocity.y > 1000:
        velocity.y = 1000
    
    velocity = move_and_slide()
    
    if position.y > 1000:
        _die()

func _on_area_2d_body_entered(body: Node2D) -> void:
    if body.is_in_group("coin"):
        body.queue_free()
        coins_collected += 1
        emit_signal("coin_collected", coins_collected)
    
    if body.is_in_group("enemy"):
        var enemy = body as Node2D
        if velocity.y > 0 and position.y < enemy.position.y - 20:
            velocity.y = JUMP_VELOCITY * 0.6
            enemy._die()
            _trigger_stomp_effect()
        else:
            _die()

func _trigger_jump_effect() -> void:
    sprite.modulate = Color.WHITE
    var tween = create_tween()
    tween.tween_property(sprite, "modulate:a", 0.5, 0.05)
    tween.tween_property(sprite, "modulate:a", 1.0, 0.05)

func _trigger_stomp_effect() -> void:
    sprite.modulate = Color.YELLOW
    var tween = create_tween()
    tween.tween_property(sprite, "modulate:a", 0.7, 0.1)
    tween.tween_property(sprite, "modulate:a", 1.0, 0.1)

func _die() -> void:
    emit_signal("player_died")
    queue_free()

signal coin_collected(amount: int)
signal player_died
