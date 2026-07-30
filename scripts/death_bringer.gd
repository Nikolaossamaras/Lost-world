extends CharacterBody2D

# Stats
var max_health = 300
var health = 300
var speed = 40
var attack_damage = 30
var enemy_type = "Death Bringer"

# Phase system
var phase = 1

# States
var player_chase = false 
var can_take_damage = true
var player_in_hit_zone = false
var player_in_attack_range = false
var player = null
var is_dead = false
var is_attacking = false
var attack_cooldown = true
var current_dir = "right"
var facing_right = true

# Projectile attack (Phase 2 only)
var projectile_scene = preload("res://death_projectile.tscn")
var projectile_cooldown = true

func _ready():
	$detection_area.body_entered.connect(_on_detection_area_body_entered)
	$detection_area.body_exited.connect(_on_detection_area_body_exited)
	$hit_area.body_entered.connect(_on_hit_area_body_entered)
	$hit_area.body_exited.connect(_on_hit_area_body_exited)
	$animation.animation_finished.connect(_on_animation_finished)
	$animation.play("idle")
	update_health_label()

func update_health_label():
	$health.text = str(health) + "/" + str(max_health)

func _physics_process(_delta):
	if is_dead:
		return
	
	deal_with_damage()
	
	if is_attacking:
		velocity = Vector2.ZERO
		return
	
	# Phase 2: Random projectile attack
	if phase == 2 and projectile_cooldown and player != null and not player_in_attack_range:
		if randf() < 0.02:
			spawn_projectile()
	
	# Melee attack if player in attack_area
	if player_in_attack_range and attack_cooldown and player != null:
		start_attack()
		return
	
	if player_chase and player != null:
		var direction = global_position.direction_to(player.global_position)
		var distance = global_position.distance_to(player.global_position)
		
		if distance > 30:
			velocity = direction * speed
			move_and_slide()
			
			if not is_attacking:
				$animation.play("walk")
			
			if abs(direction.x) > 0.3:
				if direction.x < 0:
					$animation.flip_h = false
					current_dir = "left"
					facing_right = false
				else:
					$animation.flip_h = true
					current_dir = "right"
					facing_right = true
		else:
			velocity = Vector2.ZERO
			if not is_attacking:
				$animation.play("idle")
	else:
		velocity = Vector2.ZERO
		if not is_attacking:
			$animation.play("idle")

func spawn_projectile():
	is_attacking = true
	projectile_cooldown = false
	velocity = Vector2.ZERO
	
	print("Death Bringer spawns projectile!")
	$animation.stop()
	$animation.play("attack_range")
	
	var projectile = projectile_scene.instantiate()
	projectile.global_position = $range_atc_spawn_loc.global_position
	
	if player != null:
		projectile.direction = global_position.direction_to(player.global_position)
	
	get_parent().add_child(projectile)

func start_attack():
	is_attacking = true
	attack_cooldown = false
	velocity = Vector2.ZERO
	
	$animation.stop()
	$animation.play("attack_melee")
	
	if player != null:
		global.health -= attack_damage
		print("Death Bringer hit player for ", attack_damage, " damage! Player health: ", player.health)
		global.show_notification("Death Bringer attacks! -" + str(attack_damage) + " HP")
	
	print("Death Bringer attacking!")

func _on_animation_finished():
	var anim = $animation.animation
	print("Animation finished: ", anim)
	
	if anim == "attack_melee":
		is_attacking = false
		$animation.play("idle")
		
		await get_tree().create_timer(1.5).timeout
		attack_cooldown = true
	
	if anim == "attack_range":
		is_attacking = false
		$animation.play("idle")
		
		await get_tree().create_timer(2.0).timeout
		projectile_cooldown = true

func enter_phase_2():
	phase = 2
	speed = 60
	attack_damage = 40
	print("Death Bringer enters Phase 2!")
	global.show_notification("Death Bringer is enraged!")

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body
		player_chase = true
		print("Death Bringer detected player!")

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player = null
		player_chase = false

func enemy():
	pass

func _on_hit_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_hit_zone = true 

func _on_hit_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_hit_zone = false

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if $animation.flip_h==false:
			player_in_attack_range = true

func _on_attack_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		if $animation.flip_h==false:
			player_in_attack_range = false

func _on_attack_area_2_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if $animation.flip_h==true:
			player_in_attack_range = true

func _on_attack_area_2_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		if $animation.flip_h==true:
			player_in_attack_range = false

func deal_with_damage():
	if is_dead:
		return
	
	if player_in_hit_zone and global.player_cur_attack == true:
		if can_take_damage:
			health = health - global.player_attack_damage
			can_take_damage = false
			update_health_label()
			print("Death Bringer health = ", health, "/", max_health)
			global.show_notification("Death Bringer: " + str(health) + "/" + str(max_health))
			
			@warning_ignore("integer_division")
			if health <= max_health / 2 and phase == 1:
				enter_phase_2()
			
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
				return
			
			await get_tree().create_timer(0.5).timeout
			can_take_damage = true

func die():
	if is_dead:
		return
	
	is_dead = true
	is_attacking = false
	player_chase = false
	velocity = Vector2.ZERO
	
	set_physics_process(false)
	
	$hit_area/CollisionShape2D.set_deferred("disabled", true)
	$attack_area/CollisionShape2D.set_deferred("disabled", true)
	$detection_area/CollisionShape2D.set_deferred("disabled", true)
	$range_atc_spawn_loc/CollisionShape2D.set_deferred("disabled", true)
	if $CollisionShape2D:
		$CollisionShape2D.set_deferred("disabled", true)
	
	$health.visible = false
	
	print("Death Bringer defeated!")
	
	if $animation.animation_finished.is_connected(_on_animation_finished):
		$animation.animation_finished.disconnect(_on_animation_finished)
	
	$animation.stop()
	$animation.play("death")
	await $animation.animation_finished
	
	boss_defeated()

func boss_defeated():
	if global.active_quest == enemy_type:
		global.quest_progress += 1
		print("Quest progress: ", global.quest_progress, "/", global.quest_target)
		global.show_notification(str(global.quest_progress) + "/" + str(global.quest_target) + " " + enemy_type)
		
		if global.quest_progress >= global.quest_target:
			global.completed_quest = true
			global.show_notification("Quest Complete!")
			
	global.add_xp(200)  # ADD THIS LINE
	var coin_reward = int(100 * (1.0 + global.bonus_coin_drop))
	global.coins += coin_reward
	global.show_notification("+" + str(coin_reward) + " coins!")
	global.show_notification("Death Bringer defeated! +50 coins!")
	
	print("Death Bringer removed")
	queue_free()
