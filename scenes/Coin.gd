extends Area2D

var rotation_speed = 2.0
var bob_speed = 3.0
var bob_height = 8.0
var start_y: float

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
    start_y = position.y

func _process(delta: float) -> void:
    rotation += rotation_speed * delta
    
    var time = Time.get_ticks_msec() / 1000.0
    position.y = start_y + sin(time * bob_speed) * bob_height

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        queue_free()
