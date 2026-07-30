extends CharacterBody2D
var is_opened = false

func _ready():
	$AnimatedSprite2D.animation_finished.connect(_on_animated_sprite_2d_animation_finished)
	$AnimatedSprite2D.play("default")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if is_opened == false:
			$AnimatedSprite2D.play("open")
			is_opened = true
			global.coins+=1
			global.show_notification("Coin")  # Show the popup
	
func _on_animated_sprite_2d_animation_finished() -> void:
	if $AnimatedSprite2D.animation == "open":
		$AnimatedSprite2D.play("opened")
