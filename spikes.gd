extends CharacterBody2D

var can_attack = false
var player_in_damage_zone = false
var player = null
var damage = 20
var damage_cooldown = true

func _ready() -> void:
	$AnimatedSprite2D.play("idle")
	# Don't connect signals here - they're already connected in editor

@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	if can_attack and player_in_damage_zone and player != null and damage_cooldown:
		deal_damage()

func deal_damage():
	player.health -= damage
	damage_cooldown = false
	print("Spikes hit player! Player health: ", player.health)
	global.show_notification("Spikes! -" + str(damage) + " HP")
	
	await get_tree().create_timer(1.0).timeout
	damage_cooldown = true

func _on_activation_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		$AnimatedSprite2D.play("attack")
		can_attack = true

func _on_activation_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		can_attack = false
		$AnimatedSprite2D.play("idle")

func _on_damage_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_damage_zone = true
		player = body

func _on_damage_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_damage_zone = false
		player = null
