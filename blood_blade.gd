extends Area2D

var damage = 50
var player_in_area = false
var player = null
var has_dealt_damage = false

func _ready():
	# Start invisible blade, show warning circle
	$BladeSprite.visible = false
	$WarningCircle.visible = true
	$WarningCircle.modulate = Color(1, 0, 0, 0.5)  # Red, semi-transparent
	$CollisionShape2D.set_deferred("disabled", true)
	
	# Connect signals
	$WarningTimer.timeout.connect(_on_warning_timer_timeout)
	$DamageTimer.timeout.connect(_on_damage_timer_timeout)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Start warning phase
	$WarningTimer.start()
	
	# Animate warning circle (pulsing)
	animate_warning()

func animate_warning():
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property($WarningCircle, "scale", Vector2(1.2, 1.2), 0.15)
	tween.tween_property($WarningCircle, "scale", Vector2(1.0, 1.0), 0.15)

func _on_warning_timer_timeout():
	# Warning done, blade falls
	$WarningCircle.visible = false
	$BladeSprite.visible = true
	$CollisionShape2D.set_deferred("disabled", false)
	
	# Animate blade falling
	$BladeSprite.position.y = -100
	var tween = create_tween()
	tween.tween_property($BladeSprite, "position:y", 0, 0.2)
	tween.tween_callback(_on_blade_landed)

func _on_blade_landed():
	# Check if player is in area and deal damage
	if player_in_area and player != null and not has_dealt_damage:
		player.health -= damage
		has_dealt_damage = true
		print("Blood blade hit player for ", damage, " damage!")
		global.show_notification("Hit by Blood Blade! -" + str(damage) + " HP")
	
	# Start despawn timer
	$DamageTimer.start()

func _on_body_entered(body: Node2D):
	if body.has_method("player"):
		player_in_area = true
		player = body
		# If blade already landed, deal damage
		if $BladeSprite.visible and not has_dealt_damage:
			player.health -= damage
			has_dealt_damage = true
			print("Blood blade hit player for ", damage, " damage!")
			global.show_notification("Hit by Blood Blade! -" + str(damage) + " HP")

func _on_body_exited(body: Node2D):
	if body.has_method("player"):
		player_in_area = false
		player = null

func _on_damage_timer_timeout():
	# Fade out and remove
	var tween = create_tween()
	tween.tween_property($BladeSprite, "modulate:a", 0, 0.3)
	tween.tween_callback(queue_free)
