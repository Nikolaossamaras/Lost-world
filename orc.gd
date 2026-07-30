extends CharacterBody2D
var speed = 40
var player_chase = false 
var can_take_damage = true
var health = 150
var player_in_detection = false
var player = null
var enemy_type = "Orcs"
var attack_damage = 15
var attack_cooldown = true
var is_attacking = false
var is_dead = false
var current_dir = "front"

func _ready():
	$detection_area.body_entered.connect(_on_detection_area_body_entered)
	$detection_area.body_exited.connect(_on_detection_area_body_exited)
	$enemy_hitbox.body_entered.connect(_on_enemy_hitbox_body_entered)
	$enemy_hitbox.body_exited.connect(_on_enemy_hitbox_body_exited)
	$take_damage_cooldown.timeout.connect(_on_take_damage_cooldown_timeout)
	$attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timeout)
	$AnimatedSprite2D.animation_finished.connect(_on_animation_finished)
	$AnimatedSprite2D.play("idle_front")

@warning_ignore("unused_parameter")
func _physics_process(delta):
	if is_dead:
		return
	
	deal_with_damage()
	
	if is_attacking:
		velocity = Vector2.ZERO
		return
	
	if player_in_detection and attack_cooldown and player != null:
		start_attack()
		return
	
	if player_chase and player != null:
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		
		if abs(direction.x) > abs(direction.y):
			current_dir = "side"
			if direction.x < 0:
				$AnimatedSprite2D.flip_h = false
			else:
				$AnimatedSprite2D.flip_h = true
			$AnimatedSprite2D.play("walk_side")
		else:
			$AnimatedSprite2D.flip_h = false
			if direction.y < 0:
				current_dir = "back"
				$AnimatedSprite2D.play("walk_back")
			else:
				current_dir = "front"
				$AnimatedSprite2D.play("walk_front")
	else:
		velocity = Vector2.ZERO
		play_idle()

func play_idle():
	if current_dir == "side":
		$AnimatedSprite2D.play("idle_side")
	elif current_dir == "back":
		$AnimatedSprite2D.play("idle_back")
	else:
		$AnimatedSprite2D.play("idle_front")

func start_attack():
	is_attacking = true
	attack_cooldown = false
	velocity = Vector2.ZERO
	
	if player != null:
		var direction = (player.global_position - global_position).normalized()
		
		if abs(direction.x) > abs(direction.y):
			$AnimatedSprite2D.play("attack_side")
			if direction.x < 0:
				$AnimatedSprite2D.flip_h = true
			else:
				$AnimatedSprite2D.flip_h = false
		else:
			if direction.y < 0:
				$AnimatedSprite2D.play("attack_back")
			else:
				$AnimatedSprite2D.play("attack_front")
	
	player.health -= attack_damage
	$attack_cooldown_timer.start()
	print("Orc hit player! Player health: ", player.health)
	
func _on_animation_finished():
	var anim = $AnimatedSprite2D.animation
	
	if is_attacking:
		if anim == "attack_front" or anim == "attack_back" or anim == "attack_side":
			is_attacking = false
			

func _on_attack_cooldown_timeout():
	attack_cooldown = true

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
		player_in_detection = true 

func _on_enemy_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_detection = false

func deal_with_damage():
	if player_in_detection and global.player_cur_attack == true:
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
					if player.health > 100:
						player.health = 100
					print("Lifesteal: +" + str(heal_amount) + " HP")
					global.show_notification("Lifesteal: +" + str(heal_amount) + " HP")
				global.lifesteal_pending = false
			
			if health <= 0:
				die()

func die():
	if is_dead:
		return
	
	is_dead = true
	is_attacking = false
	player_chase = false
	velocity = Vector2.ZERO
	
	# Disable collisions
	if $CollisionShape2D:
		$CollisionShape2D.set_deferred("disabled", true)
	if $enemy_hitbox.get_node_or_null("CollisionShape2D"):
		$enemy_hitbox/CollisionShape2D.set_deferred("disabled", true)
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
	
	# Disconnect animation_finished to prevent attack logic from running
	if $AnimatedSprite2D.animation_finished.is_connected(_on_animation_finished):
		$AnimatedSprite2D.animation_finished.disconnect(_on_animation_finished)
	
	global.add_xp(25)  # ADD THIS LINE
	# Force stop and play death
	print("Playing orc death animation")
	$AnimatedSprite2D.stop()
	await get_tree().process_frame  # Wait one frame
	$AnimatedSprite2D.play("death")
	await $AnimatedSprite2D.animation_finished
	print("Orc removed")
	queue_free()
	

func _on_take_damage_cooldown_timeout() -> void:
	can_take_damage = true
