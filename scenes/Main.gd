extends Node2D

func _ready() -> void:
    var level = load("res://scenes/Level.tscn").instantiate()
    add_child(level)
