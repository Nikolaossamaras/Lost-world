extends CharacterBody2D

var projectile_scene = preload("res://player_projictile.tscn")
var projectile_cooldown = true

var save_notification_timer = 0.0
var show_save_notification = false

const speed = 100
var current_dir = "none"

var enemy_inattack_range = false
var enemy_attack_cooldown = true 
var health = global.max_health
var player_alive = true

var attack_ip = false
var inventory_open = false
var selected_item_index = -1
var can_heal = true

func _ready():
	print(global.xp)
	add_to_group("player")
	$AnimatedSprite2D.play("front idle")
	$InventoryUI.visible = false
	$InventoryUI.process_mode = Node.PROCESS_MODE_ALWAYS
	$InventoryUI/CloseButton.pressed.connect(close_inventory)
	
	# Connect all 12 item slots to selection
	$InventoryUI/item1.item_selected.connect(_on_item1_selected)
	$InventoryUI/item2.item_selected.connect(_on_item2_selected)
	$InventoryUI/item3.item_selected.connect(_on_item3_selected)
	$InventoryUI/item4.item_selected.connect(_on_item4_selected)
	$InventoryUI/item5.item_selected.connect(_on_item5_selected)
	$InventoryUI/item6.item_selected.connect(_on_item6_selected)
	$InventoryUI/item7.item_selected.connect(_on_item7_selected)
	$InventoryUI/item8.item_selected.connect(_on_item8_selected)
	$InventoryUI/item9.item_selected.connect(_on_item9_selected)
	$InventoryUI/item10.item_selected.connect(_on_item10_selected)
	$InventoryUI/item11.item_selected.connect(_on_item11_selected)
	$InventoryUI/item12.item_selected.connect(_on_item12_selected)
	
	# Connect use/cancel buttons
	$InventoryUI/UsePanel.visible = false
	$InventoryUI/UsePanel/UseButton.pressed.connect(_on_use_item)
	$InventoryUI/UsePanel/CancelButton.pressed.connect(_on_cancel_use)
	
	# Death UI setup
	$Death.visible = false
	$Death.process_mode = Node.PROCESS_MODE_ALWAYS
	$Death/Panel/Respawn.pressed.connect(respawn_player)
	
	current_camera()

func _physics_process(delta: float) -> void:
	if not player_alive:
		return
		
	if global.in_cutscene:
		return
	
	player_movement(delta)
	enemy_attack()
	attack()
	current_camera()
	
	if health <= 0:
		player_alive = false
		health = 0 
		print("player died")
		show_death_screen()

func _process(delta):
	if global.mana < global.max_mana:
		global.mana += global.mana_regen * delta
		if global.mana > global.max_mana:
			global.mana = global.max_mana
	
	update_hud()
	
	# Save notification timer
	if show_save_notification:
		save_notification_timer -= delta
		if save_notification_timer <= 0:
			show_save_notification = false
			$SaveNotification.visible = false

func save_game_data():
	var save_data = global.save_game()
	
	if save_data:
		save_data["player_health"] = health
		save_data["player_x"] = position.x
		save_data["player_y"] = position.y
		
		var file = FileAccess.open(global.save_file_path, FileAccess.WRITE)
		if file:
			var json_string = JSON.stringify(save_data, "\t")
			file.store_string(json_string)
			file.close()
			
			global.show_notification("Game Saved!")
			print("Game saved at position: ", position)
		else:
			global.show_notification("Save Failed!")

func load_game_data():
	var save_data = global.load_game()
	
	if save_data:
		health = save_data.get("player_health", 100)
		print("Game loaded! Health: ", health)
		
func update_hud():
	$HUD/HealthLabel.text = "HP: " + str(health) + "/"+str(global.max_health)
	$HUD/ManaLabel.text = "Mana: " + str(int(global.mana)) + "/" + str(global.max_mana)
	$HUD/LevelLabel.text = "Level: " + str(global.level)  # ADD THIS LINE
func show_death_screen():
	$Death.visible = true
	get_tree().paused = true

func respawn_player():
	$Death.visible = false
	get_tree().paused = false
	health = 100
	player_alive = true
	global.mana = global.max_mana
	position.x = global.player_start_posx
	position.y = global.player_start_posy
	global.current_scene = "world"
	get_tree().change_scene_to_file("res://scenes/world.tscn")
	
var projectile_mana_cost = 50

func shoot_projectile():
	if not global.has_projectile:
		global.show_notification("You don't have the Projectile Spell!")
		return
	
	if not projectile_cooldown:
		global.show_notification("Projectile on cooldown!")
		return
	
	if global.mana < projectile_mana_cost:
		global.show_notification("Not enough mana! Need " + str(projectile_mana_cost))
		print("Not enough mana to shoot!")
		return
	
	global.mana -= projectile_mana_cost
	projectile_cooldown = false
	
	var projectile = projectile_scene.instantiate()
	projectile.global_position = $projectile_spawn_location.global_position
	projectile.damage = global.projectile_damage
	
	if current_dir == "right":
		projectile.direction = Vector2(1, 0)
	elif current_dir == "left":
		projectile.direction = Vector2(-1, 0)
	elif current_dir == "up":
		projectile.direction = Vector2(0, -1)
	elif current_dir == "down":
		projectile.direction = Vector2(0, 1)
	else:
		projectile.direction = Vector2(1, 0)
	
	get_parent().add_child(projectile)
	print("Player shot projectile! Damage: ", global.projectile_damage)
	global.show_notification("Projectile! -" + str(projectile_mana_cost) + " mana")
	
	await get_tree().create_timer(1.0).timeout
	projectile_cooldown = true
	
func _input(event):
	if event.is_action_pressed("inventory"):
		toggle_inventory()
	if event.is_action_pressed("heal"):
		heal_player()
	if event.is_action_pressed("shoot"):
		shoot_projectile()
	if event.is_action_pressed("save"):
		save_game_data()

func toggle_inventory():
	if inventory_open:
		close_inventory()
	else:
		open_inventory()

func open_inventory():
	inventory_open = true
	$InventoryUI.visible = true
	$InventoryUI/UsePanel.visible = false
	selected_item_index = -1
	update_inventory_display()
	update_coins_display()
	get_tree().paused = true

func close_inventory():
	inventory_open = false
	$InventoryUI.visible = false
	$InventoryUI/UsePanel.visible = false
	selected_item_index = -1
	get_tree().paused = false

func update_inventory_display():
	var item_slots = [
		$InventoryUI/item1,
		$InventoryUI/item2,
		$InventoryUI/item3,
		$InventoryUI/item4,
		$InventoryUI/item5,
		$InventoryUI/item6,
		$InventoryUI/item7,
		$InventoryUI/item8,
		$InventoryUI/item9,
		$InventoryUI/item10,
		$InventoryUI/item11,
		$InventoryUI/item12
	]
	
	# Clear all slots
	for slot in item_slots:
		slot.clear()
	
	if global.inventory.size() == 0:
		for slot in item_slots:
			slot.add_item("Empty")
	else:
		for i in range(item_slots.size()):
			if i < global.inventory.size():
				item_slots[i].add_item(global.inventory[i])
			else:
				item_slots[i].add_item("Empty")

func update_coins_display():
	$InventoryUI/CoinsLabel.text = "Coins: " + str(global.coins)
	$InventoryUI/attack_dmg.text = "YOUR ATTACK DAMAGE IS " + str(global.player_attack_damage)
	
@warning_ignore("unused_parameter")
func _on_item1_selected(index):
	select_item(0)

@warning_ignore("unused_parameter")
func _on_item2_selected(index):
	select_item(1)

@warning_ignore("unused_parameter")
func _on_item3_selected(index):
	select_item(2)

@warning_ignore("unused_parameter")
func _on_item4_selected(index):
	select_item(3)

@warning_ignore("unused_parameter")
func _on_item5_selected(index):
	select_item(4)

@warning_ignore("unused_parameter")
func _on_item6_selected(index):
	select_item(5)

@warning_ignore("unused_parameter")
func _on_item7_selected(index):
	select_item(6)

@warning_ignore("unused_parameter")
func _on_item8_selected(index):
	select_item(7)

@warning_ignore("unused_parameter")
func _on_item9_selected(index):
	select_item(8)

@warning_ignore("unused_parameter")
func _on_item10_selected(index):
	select_item(9)

@warning_ignore("unused_parameter")
func _on_item11_selected(index):
	select_item(10)

@warning_ignore("unused_parameter")
func _on_item12_selected(index):
	select_item(11)

func select_item(slot_index):
	if slot_index < global.inventory.size():
		selected_item_index = slot_index
		var item_name = global.inventory[slot_index]
		
		if item_name == "Blood Blade":
			if global.blood_blade_equipped:
				$InventoryUI/UsePanel/Label.text = "Unequip Blood Blade?"
			else:
				$InventoryUI/UsePanel/Label.text = "Equip Blood Blade?"
		else:
			$InventoryUI/UsePanel/Label.text = "Use " + item_name + "?"
		
		$InventoryUI/UsePanel.visible = true
	else:
		$InventoryUI/UsePanel.visible = false
		selected_item_index = -1	

func _on_use_item():
	if selected_item_index != -1 and selected_item_index < global.inventory.size():
		var item_name = global.inventory[selected_item_index]
		
		if item_name == "Sword 1":
			global.player_attack_damage += 5
			print("Damage boosted by 5! Current damage: ", global.player_attack_damage)
			global.show_notification("Damage +5")
			global.remove_item(item_name)
		elif item_name == "Sword 2":
			global.player_attack_damage += 10
			print("Damage boosted by 10! Current damage: ", global.player_attack_damage)
			global.show_notification("Damage +10")
			global.remove_item(item_name)
		elif item_name == "Blood Blade":
			if global.blood_blade_equipped:
				unequip_blood_blade()
			else:
				equip_blood_blade()
		else:
			print("Used: " + item_name)
			global.show_notification("Used " + item_name)
			global.remove_item(item_name)
		
		$InventoryUI/UsePanel.visible = false
		selected_item_index = -1
		update_inventory_display()

func equip_blood_blade():
	global.blood_blade_equipped = true
	global.player_attack_damage += global.blood_blade_damage
	print("Blood Blade equipped! Damage: ", global.player_attack_damage)
	global.show_notification("Blood Blade equipped! +50 damage, lifesteal active")

func unequip_blood_blade():
	global.blood_blade_equipped = false
	global.player_attack_damage -= global.blood_blade_damage
	print("Blood Blade unequipped! Damage: ", global.player_attack_damage)
	global.show_notification("Blood Blade unequipped")

func _on_cancel_use():
	$InventoryUI/UsePanel.visible = false
	selected_item_index = -1

func heal_player():
	if not can_heal:
		print("Heal on cooldown!")
		global.show_notification("Heal on cooldown!")
	elif health >= global.max_health:
		print("Already at full health!")
		global.show_notification("Full HP!")
	elif global.mana < global.heal_mana_cost:
		print("Not enough mana!")
		global.show_notification("Not enough mana!")
	else:
		var heal_amount = int(20 * (1.0 + global.bonus_heal_effectiveness))
		health += heal_amount
		if health > global.max_health:
			health = global.max_health
		global.mana -= global.heal_mana_cost
		can_heal = false
		$cooldown_heal.start()
		print("Healed! Health: ", health, " Mana: ", global.mana)
		global.show_notification("Healed +" + str(heal_amount) + " HP")
		

func _on_cooldown_heal_timeout() -> void:
	can_heal = true
	print("Heal ready!")

func play_anim(movement):
	var dir = current_dir
	var anim = $AnimatedSprite2D 
	
	if dir == "right":
		anim.flip_h = false
		if movement == 1:
			anim.play("side walk")
		elif movement == 0:
			if attack_ip == false:
				anim.play("side idle")
	if dir == "left":
		anim.flip_h = true
		if movement == 1:
			anim.play("side walk")
		elif movement == 0:
			if attack_ip == false:
				anim.play("side idle")
	if dir == "down":
		anim.flip_h = false
		if movement == 1:
			anim.play("front walk")
		elif movement == 0:
			if attack_ip == false:
				anim.play("front idle")
	if dir == "up":
		anim.flip_h = false
		if movement == 1:
			anim.play("back walk")
		elif movement == 0:
			if attack_ip == false:
				anim.play("back idle")
const base_speed = 75
@warning_ignore("unused_parameter")
func player_movement(delta):
	@warning_ignore("shadowed_variable")
	var speed = base_speed + global.bonus_movement_speed
	if Input.is_action_pressed("ui_right") or Input.is_action_pressed("d"):
		current_dir = "right"
		play_anim(1)
		velocity.x = speed
		velocity.y = 0
	elif Input.is_action_pressed("ui_left") or Input.is_action_pressed("a"):
		current_dir = "left"
		play_anim(1)
		velocity.x = -speed
		velocity.y = 0
	elif Input.is_action_pressed("ui_down") or Input.is_action_pressed("s"):
		current_dir = "down"
		play_anim(1)
		velocity.x = 0
		velocity.y = speed
	elif Input.is_action_pressed("ui_up") or Input.is_action_pressed("w"):
		current_dir = "up"
		play_anim(1)
		velocity.x = 0
		velocity.y = -speed
	else:
		play_anim(0)
		velocity.x = 0
		velocity.y = 0
	
	move_and_slide()

func player():
	pass

func _on_player_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("enemy"):
		enemy_inattack_range = true

func _on_player_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("enemy"):
		enemy_inattack_range = false

func enemy_attack():
	if enemy_inattack_range and enemy_attack_cooldown:
		health = health - 20
		enemy_attack_cooldown = false
		$cooldown_attack.start()
		print(health)

func _on_cooldown_attack_timeout() -> void:
	enemy_attack_cooldown = true

func attack():
	var dir = current_dir
	
	if Input.is_action_just_pressed("attack"):
		global.player_cur_attack = true
		print("Attacking with damage: ", global.player_attack_damage)
		attack_ip = true
		
		if global.blood_blade_equipped:
			global.lifesteal_pending = true
		
		if dir == "right":
			$AnimatedSprite2D.flip_h = false
			$AnimatedSprite2D.play("side attack")
			$deal_attack_timer.start()
		if dir == "left":
			$AnimatedSprite2D.flip_h = true
			$AnimatedSprite2D.play("side attack")
			$deal_attack_timer.start()
		if dir == "down":
			$AnimatedSprite2D.play("front attack")
			$deal_attack_timer.start()
		if dir == "up":
			$AnimatedSprite2D.play("back attack")
			$deal_attack_timer.start()
			
func _on_deal_attack_timer_timeout() -> void:
	$deal_attack_timer.stop()
	global.player_cur_attack = false
	attack_ip = false

func current_camera():
	if global.current_scene == "world":
		$world_cam.enabled = true
		$forest_cam.enabled = false
		$city_cam.enabled = false
		$taverna_cam.enabled = false
		$guild_cam.enabled = false
		$dungeon_entry_cam.enabled = false
		$deep_forest_cam.enabled = false
		$house_cam.enabled = false
		$mansion_cam.enabled = false
		$dungeon_cam.enabled = false
	if global.current_scene == "city":
		$world_cam.enabled = false
		$guild_cam.enabled = false
		$city_cam.enabled = true
		$forest_cam.enabled = false
		$taverna_cam.enabled = false
		$deep_forest_cam.enabled = false
		$mansion_cam.enabled = false
		$house_cam.enabled = false
		$dungeon_entry_cam.enabled = false
		$dungeon_cam.enabled = false
	if global.current_scene == "forest":
		$world_cam.enabled = false
		$guild_cam.enabled = false
		$city_cam.enabled = false
		$forest_cam.enabled = true
		$taverna_cam.enabled = false
		$dungeon_entry_cam.enabled = false
		$deep_forest_cam.enabled = false
		$house_cam.enabled = false
		$mansion_cam.enabled = false
		$dungeon_cam.enabled = false
	if global.current_scene == "taverna":
		$world_cam.enabled = false
		$guild_cam.enabled = false
		$city_cam.enabled = false
		$forest_cam.enabled = false
		$taverna_cam.enabled = true
		$deep_forest_cam.enabled = false
		$house_cam.enabled = false
		$dungeon_entry_cam.enabled = false
		$mansion_cam.enabled = false
		$dungeon_cam.enabled = false
	if global.current_scene == "guild":
		$world_cam.enabled = false
		$guild_cam.enabled = true
		$city_cam.enabled = false
		$forest_cam.enabled = false
		$taverna_cam.enabled = false
		$deep_forest_cam.enabled = false
		$house_cam.enabled = false
		$mansion_cam.enabled = false
		$dungeon_entry_cam.enabled = false
		$dungeon_cam.enabled = false
	if global.current_scene == "3_rd_house":
		$world_cam.enabled = false
		$guild_cam.enabled = false
		$city_cam.enabled = false
		$forest_cam.enabled = false
		$taverna_cam.enabled = false
		$house_cam.enabled = true 
		$deep_forest_cam.enabled = false
		$mansion_cam.enabled = false
		$dungeon_entry_cam.enabled = false
		$dungeon_cam.enabled = false
	if global.current_scene == "deep_forest":
		$world_cam.enabled = false
		$guild_cam.enabled = false
		$city_cam.enabled = false
		$forest_cam.enabled = false
		$taverna_cam.enabled = false
		$house_cam.enabled = false
		$mansion_cam.enabled = false
		$deep_forest_cam.enabled = true
		$dungeon_entry_cam.enabled = false
		$dungeon_cam.enabled = false
	if global.current_scene == "mansion":
		$world_cam.enabled = false
		$guild_cam.enabled = false
		$city_cam.enabled = false
		$forest_cam.enabled = false
		$taverna_cam.enabled = false
		$house_cam.enabled = false
		$deep_forest_cam.enabled = false
		$mansion_cam.enabled = true
		$dungeon_entry_cam.enabled = false
		$dungeon_cam.enabled = false
	if global.current_scene == "dungeon_entry":
		$world_cam.enabled = false
		$guild_cam.enabled = false
		$city_cam.enabled = false
		$forest_cam.enabled = false
		$taverna_cam.enabled = false
		$house_cam.enabled = false
		$deep_forest_cam.enabled = false
		$mansion_cam.enabled = false
		$dungeon_entry_cam.enabled = true
		$dungeon_cam.enabled = false
	if global.current_scene == "dungeon":
		$world_cam.enabled = false
		$guild_cam.enabled = false
		$city_cam.enabled = false
		$forest_cam.enabled = false
		$taverna_cam.enabled = false
		$house_cam.enabled = false
		$deep_forest_cam.enabled = false
		$mansion_cam.enabled = false
		$dungeon_entry_cam.enabled = false
		$dungeon_cam.enabled = true
