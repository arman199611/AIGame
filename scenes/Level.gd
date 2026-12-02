extends Node2D

@onready var player: Player = $Player
@onready var camera: Camera2D = $Camera2D
@onready var coin_ui: Label = $CoinUI
@onready var message_label: Label = $MessageLabel

var coins_total = 0
var coins_collected = 0
var level_complete = false

func _ready() -> void:
    player.coin_collected.connect(_on_coin_collected)
    player.player_died.connect(_on_player_died)
    
    coins_total = get_tree().get_nodes_in_group("coin").size()
    _update_coin_ui()
    
    camera.current = true

func _process(delta: float) -> void:
    if player:
        var target_pos = camera.position
        target_pos.x = lerp(camera.position.x, player.position.x, 0.1)
        camera.position = target_pos

func _on_coin_collected(amount: int) -> void:
    coins_collected = amount
    _update_coin_ui()
    
    if coins_collected >= coins_total and coins_total > 0:
        _complete_level()

func _update_coin_ui() -> void:
    if coin_ui:
        coin_ui.text = "Coins: %d/%d" % [coins_collected, coins_total]

func _on_player_died() -> void:
    message_label.text = "You died! Restarting..."
    message_label.show()
    var tween = create_tween()
    tween.tween_interval(1.0)
    tween.tween_callback(_restart_level)

func _restart_level() -> void:
    get_tree().reload_current_scene()

func _complete_level() -> void:
    level_complete = true
    message_label.text = "Level Complete! All coins collected!"
    message_label.show()
    
    var tween = create_tween()
    tween.tween_interval(2.0)
    tween.tween_callback(_next_level)

func _next_level() -> void:
    get_tree().reload_current_scene()
