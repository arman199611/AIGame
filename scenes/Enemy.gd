extends CharacterBody2D

const SPEED = 80.0
const GRAVITY = ProjectSettings.get_setting("physics/2d/default_gravity").to_float()

var direction = 1.0
var start_position: Vector2

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
    start_position = position

func _physics_process(delta: float) -> void:
    var velocity = velocity
    velocity.y += GRAVITY * delta
    velocity.x = direction * SPEED
    
    var ray_start = position + Vector2(direction * 20, 10)
    var ray_end = ray_start + Vector2(0, 40)
    var space_state = get_world_2d().direct_space_state
    var query = PhysicsRayQueryParameters2D.create(ray_start, ray_end)
    var result = space_state.intersect_ray(query)
    
    if result.is_empty():
        direction *= -1
        sprite.flip_h = direction < 0
    
    var wall_start = position + Vector2(direction * 18, -10)
    var wall_end = wall_start + Vector2(direction * 15, 0)
    var wall_query = PhysicsRayQueryParameters2D.create(wall_start, wall_end)
    var wall_result = space_state.intersect_ray(wall_query)
    
    if wall_result.has_collider():
        direction *= -1
        sprite.flip_h = direction < 0
    
    velocity = move_and_slide()

func _die() -> void:
    emit_signal("enemy_died")
    queue_free()

signal enemy_died
