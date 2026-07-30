extends CharacterBody2D

# Stats
var max_health = 500
var health = 500
var speed = 80
var attack_damage = 25
var phase = 1

# States
var player_chase = false
var player_in_detection = false
var player_in_attack_range = false
var can_take_damage = true
var attack_cooldown = true
var is_attacking = false
var is_dying = false
var current_dir = "front"

# Blood blade attack
var blood_blade_scene = preload("res://blood_blade.tscn")
var blade_attack_cooldown = true
var blade_spawn_count = 3

# References
var player = null
var enemy_type = "Vampires"

func activate():
	visible = true
	set_physics_process(true)
	print("Vampire activated!")
	
func _ready():
	# Check if vampire already defeated
	if global.vampire_defeated:
		queue_free()
		return
		
	$detection_area.body_entered.connect(_on_detection_area_body_entered)
	$detection_area.body_exited.connect(_on_detection_area_body_exited)
	$enemy_hitbox.body_entered.connect(_on_enemy_hitbox_body_entered)
	$enemy_hitbox.body_exited.connect(_on_enemy_hitbox_body_exited)
	$attack_area.body_entered.connect(_on_attack_area_body_entered)
	$attack_area.body_exited.connect(_on_attack_area_body_exited)
	$take_damage_cooldown.timeout.connect(_on_take_damage_cooldown_timeout)
	$attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timeout)
	$blade_cooldown_timer.timeout.connect(_on_blade_cooldown_timeout)
	$AnimatedSprite2D.animation_finished.connect(_on_animation_finished)
	$AnimatedSprite2D.play("idle_front")

func _physics_process(delta):
	if is_dying:
		return
	
	deal_with_damage()
	
	# Phase 2: Blood blade attack
	if phase == 2 and blade_attack_cooldown and player != null:
		spawn_blood_blades()
	
	if is_attacking:
		velocity = Vector2.ZERO
		return
	
	if player_in_attack_range and attack_cooldown and player != null:
		start_attack()
		return
	
	if player_chase and player != null:
		var direction = (player.global_position - global_position).normalized()
		
		var current_speed = speed
		if phase == 2:
			current_speed = speed * 1.5
		
		velocity = direction * current_speed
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

func spawn_blood_blades():
	if player == null:
		return
	
	blade_attack_cooldown = false
	$blade_cooldown_timer.start()
	
	print("Vampire summons blood blades!")
	
	# Store player position before loop (in case player becomes null during spawning)
	var target_position = player.global_position
	
	# Spawn blades around player position
	for i in range(blade_spawn_count):
		var blade = blood_blade_scene.instantiate()
		
		# Random offset around player
		var offset = Vector2(
			randf_range(-80, 80),
			randf_range(-80, 80)
		)
		
		blade.global_position = target_position + offset
		get_parent().add_child(blade)
		
		# Small delay between spawns
		await get_tree().create_timer(0.2).timeout
		

func _on_blade_cooldown_timeout():
	blade_attack_cooldown = true

func start_attack():
	is_attacking = true
	attack_cooldown = false
	velocity = Vector2.ZERO
	
	if player != null:
		var direction = (player.global_position - global_position).normalized()
		
		if abs(direction.x) > abs(direction.y):
			$AnimatedSprite2D.play("attack_side")
			if direction.x < 0:
				$AnimatedSprite2D.flip_h = false
			else:
				$AnimatedSprite2D.flip_h = true
		else:
			if direction.y < 0:
				$AnimatedSprite2D.play("attack_back")
			else:
				$AnimatedSprite2D.play("attack_front")
	
	var damage = attack_damage
	if phase == 2:
		damage = attack_damage + 10
	
	player.health -= damage
	$attack_cooldown_timer.start()
	print("Vampire hit player for ", damage, " damage! Player health: ", player.health)

func _on_animation_finished():
	var anim = $AnimatedSprite2D.animation
	
	if is_attacking:
		is_attacking = false
	
	if anim == "death_front" or anim == "death_back" or anim == "death_side":
		boss_defeated()

func _on_attack_cooldown_timeout():
	attack_cooldown = true

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body
		player_chase = true
		print("Vampire detected player!")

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

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_attack_range = true

func _on_attack_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_attack_range = false

func deal_with_damage():
	if player_in_detection and global.player_cur_attack == true:
		if can_take_damage:
			health = health - global.player_attack_damage
			$take_damage_cooldown.start()
			can_take_damage = false
			
			# Lifesteal check
			if global.lifesteal_pending and global.blood_blade_equipped:
				var heal_amount = int(global.player_attack_damage * global.blood_blade_lifesteal)
				if player != null:
					player.health += heal_amount
					if player.health > 100:
						player.health = 100
					print("Lifesteal: +" + str(heal_amount) + " HP")
					global.show_notification("Lifesteal: +" + str(heal_amount) + " HP")
				global.lifesteal_pending = false
			
			print("Vampire health = ", health, "/", max_health)
			global.show_notification("Vampire: " + str(health) + "/" + str(max_health))
			
			if health <= max_health / 2 and phase == 1:
				enter_phase_2()
			
			if health <= 0:
				die()

func enter_phase_2():
	phase = 2
	blade_spawn_count = 5
	print("Vampire enters Phase 2! Blood blades unleashed!")
	global.show_notification("Vampire is enraged! Watch the sky!")

func die():
	if is_dying:
		return
	
	is_dying = true
	player_chase = false
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	if $CollisionShape2D:
		$CollisionShape2D.set_deferred("disabled", true)
	if $enemy_hitbox.get_node_or_null("CollisionShape2D"):
		$enemy_hitbox/CollisionShape2D.set_deferred("disabled", true)
	if $attack_area.get_node_or_null("CollisionShape2D"):
		$attack_area/CollisionShape2D.set_deferred("disabled", true)
	if $detection_area.get_node_or_null("CollisionShape2D"):
		$detection_area/CollisionShape2D.set_deferred("disabled", true)
	
	if current_dir == "side":
		$AnimatedSprite2D.play("death_side")
	elif current_dir == "back":
		$AnimatedSprite2D.play("death_back")
	else:
		$AnimatedSprite2D.play("death_front")
	
	print("Vampire defeated!")

func boss_defeated():
	# Quest tracking
	if global.active_quest == enemy_type:
		global.quest_progress += 1
		print("Quest progress: ", global.quest_progress, "/", global.quest_target)
		global.show_notification(str(global.quest_progress) + "/" + str(global.quest_target) + " " + enemy_type)
		
		if global.quest_progress >= global.quest_target:
			global.completed_quest = true
			global.show_notification("Quest Complete!")
	
	# Rewards
	var coin_reward = int(100 * (1.0 + global.bonus_coin_drop))
	global.coins += coin_reward
	global.show_notification("+" + str(coin_reward) + " coins!")
	global.vampire_defeated = true
	global.has_blood_blade = true
	global.add_item("Blood Blade")
	
	global.show_notification("Vampire defeated! +100 coins!")
	global.show_notification("You found: Blood Blade!")
	global.add_xp(100)  # ADD THIS LINE
	queue_free()

func _on_take_damage_cooldown_timeout() -> void:
	can_take_damage = true
