extends CharacterBody2D
var speed = 60
var player_chase = false 
var can_take_damage = true
var health = 80
var player_in_detection = false
var player = null
var enemy_type = "Goblins"
var attack_damage = 10
var attack_cooldown = true
var is_attacking = false

func _ready():
	$detection_area.body_entered.connect(_on_detection_area_body_entered)
	$detection_area.body_exited.connect(_on_detection_area_body_exited)
	$enemy_hitbox.body_entered.connect(_on_enemy_hitbox_body_entered)
	$enemy_hitbox.body_exited.connect(_on_enemy_hitbox_body_exited)
	$take_damage_cooldown.timeout.connect(_on_take_damage_cooldown_timeout)
	$attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timeout)
	$AnimatedSprite2D.animation_finished.connect(_on_animation_finished)
	$AnimatedSprite2D.play("idle")

@warning_ignore("unused_parameter")
func _physics_process(delta):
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
		
		if direction.x < 0:
			$AnimatedSprite2D.flip_h = true
		else:
			$AnimatedSprite2D.flip_h = false
		
		$AnimatedSprite2D.play("walk")
	else:
		velocity = Vector2.ZERO
		$AnimatedSprite2D.play("idle")

func start_attack():
	is_attacking = true
	attack_cooldown = false
	velocity = Vector2.ZERO
	
	$AnimatedSprite2D.play("attack")
	
	player.health -= attack_damage
	$attack_cooldown_timer.start()
	print("Goblin hit player! Player health: ", player.health)

func _on_animation_finished():
	if is_attacking:
		is_attacking = false
	if $AnimatedSprite2D.animation == "death":
		queue_free()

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
	player_chase = false
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	if $CollisionShape2D:
		$CollisionShape2D.set_deferred("disabled", true)
	if $enemy_hitbox.get_node_or_null("CollisionShape2D"):
		$enemy_hitbox/CollisionShape2D.set_deferred("disabled", true)
	if $detection_area.get_node_or_null("CollisionShape2D"):
		$detection_area/CollisionShape2D.set_deferred("disabled", true)
	
	if global.active_quest == enemy_type:
		global.quest_progress += 1
		print("Quest progress: ", global.quest_progress, "/", global.quest_target)
		global.show_notification(str(global.quest_progress) + "/" + str(global.quest_target) + " " + enemy_type)
		
		if global.quest_progress >= global.quest_target:
			global.completed_quest = true
			global.show_notification("Quest Complete!")
			
	global.add_xp(20)  # ADD THIS LINE
	
	$AnimatedSprite2D.play("death")
	

func _on_take_damage_cooldown_timeout() -> void:
	can_take_damage = true
