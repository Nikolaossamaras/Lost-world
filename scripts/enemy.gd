extends CharacterBody2D
var speed = 50
var player_chase = false 
var can_take_damage = true
var health = 50
var player_inattack_zone = false
var player = null
var enemy_type = "Slimes"
var is_dead = false

@warning_ignore("unused_parameter")
func _physics_process(delta):
	if is_dead:
		return
	
	deal_with_damage()
	
	if player_chase and player != null:
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		
		$AnimatedSprite2D.play("walk")
		
		if direction.x < 0:
			$AnimatedSprite2D.flip_h = true
		else:
			$AnimatedSprite2D.flip_h = false
	else:
		velocity = Vector2.ZERO
		$AnimatedSprite2D.play("idle")

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body
		player_chase = true

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player = null
		player_chase = false

func enemy():
	pass

func _on_enemy_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_inattack_zone = true 

func _on_enemy_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_inattack_zone = false

func deal_with_damage():
	if player_inattack_zone and global.player_cur_attack == true:
		if can_take_damage:
			health = health - global.player_attack_damage
			$take_damage_cooldown.start()
			print("enemy health = ", health)
			can_take_damage = false
			
			# Lifesteal
			if global.lifesteal_pending and global.blood_blade_equipped:
				var heal_amount = int(global.player_attack_damage * global.blood_blade_lifesteal)
				if player != null:
					player.health += heal_amount
					if player.health > player.max_health:
						player.health = player.max_health
					print("Lifesteal: +" + str(heal_amount) + " HP")
					global.show_notification("Lifesteal: +" + str(heal_amount) + " HP")
				global.lifesteal_pending = false
			
			if health <= 0:
				die()

func die():
	if is_dead:
		return
	
	is_dead = true
	player_chase = false
	velocity = Vector2.ZERO
	
	# Disable collisions
	if $CollisionShape2D:
		$CollisionShape2D.set_deferred("disabled", true)
	if $Enemy_hitbox.get_node_or_null("CollisionShape2D"):
		$Enemy_hitbox/CollisionShape2D.set_deferred("disabled", true)
	if $detection_area.get_node_or_null("CollisionShape2D"):
		$detection_area/CollisionShape2D.set_deferred("disabled", true)
	
	# Quest tracking
	if global.active_quest == enemy_type:
		global.quest_progress += 1
		print("Quest progress: ", global.quest_progress, "/", global.quest_target)
		global.show_notification(str(global.quest_progress) + "/" + str(global.quest_target) + " " + enemy_type)
		
		if global.quest_progress >= global.quest_target:
			global.completed_quest = true
			global.show_notification("Quest Complete!")
	global.add_xp(15)  # ADD THIS LINE
	# Play death animation and wait for it to finish
	print("Playing death animation")
	$AnimatedSprite2D.stop()
	await get_tree().process_frame
	$AnimatedSprite2D.play("death")
	await $AnimatedSprite2D.animation_finished
	print("Slime removed")
	queue_free()

func _on_take_damage_cooldown_timeout() -> void:
	can_take_damage = true
