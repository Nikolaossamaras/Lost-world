extends CharacterBody2D

enum OreType {
	ROCK = 1,
	COPPER = 2,
	OBSIDIAN = 3,
	GOLD = 4,
	BRONITE = 5,
	EMERALD = 6,
	AMBER = 7,
	IRON = 8,
	AMETHYST = 9
}

@warning_ignore("enum_variable_without_default")
var current_ore: OreType
var ore_data = {
	OreType.ROCK: {"name": "Rock", "value": 1, "drops": 1, "hp": 20},
	OreType.COPPER: {"name": "Copper", "value": 5, "drops": 2, "hp": 40},
	OreType.OBSIDIAN: {"name": "Obsidian", "value": 10, "drops": 1, "hp": 60},
	OreType.GOLD: {"name": "Gold", "value": 20, "drops": 3, "hp": 50},
	OreType.BRONITE: {"name": "Bronite", "value": 15, "drops": 2, "hp": 45},
	OreType.EMERALD: {"name": "Emerald", "value": 50, "drops": 1, "hp": 80},
	OreType.AMBER: {"name": "Amber", "value": 25, "drops": 2, "hp": 55},
	OreType.IRON: {"name": "Iron", "value": 8, "drops": 2, "hp": 35},
	OreType.AMETHYST: {"name": "Amethyst", "value": 30, "drops": 1, "hp": 65}
}

var health = 100
var max_health = 100
var player_in_range = false
var can_take_damage = true
var is_destroyed = false
var respawn_time = 60.0

# Store original position for respawn
var spawn_position = Vector2.ZERO

func _ready() -> void:
	spawn_position = global_position
	randomize_ore()
	setup_sprite()
	setup_health()
	print("This ore is: ", get_ore_name(), " (HP: ", health, ")")
	
	if $InteractionArea:
		$InteractionArea.body_entered.connect(_on_body_entered)
		$InteractionArea.body_exited.connect(_on_body_exited)

func randomize_ore():
	@warning_ignore("int_as_enum_without_cast")
	current_ore = randi_range(1, 9)

func setup_health():
	max_health = ore_data[current_ore]["hp"]
	health = max_health

func get_ore_name() -> String:
	return ore_data[current_ore]["name"]

func get_ore_value() -> int:
	return ore_data[current_ore]["value"]

func get_ore_drops() -> int:
	return ore_data[current_ore]["drops"]

func setup_sprite():
	if $AnimatedSprite2D:
		match current_ore:
			OreType.ROCK:
				$AnimatedSprite2D.play("1.rock")
			OreType.COPPER:
				$AnimatedSprite2D.play("2.copper")
			OreType.OBSIDIAN:
				$AnimatedSprite2D.play("3.obsidian")
			OreType.GOLD:
				$AnimatedSprite2D.play("4.gold")
			OreType.BRONITE:
				$AnimatedSprite2D.play("5.bronite")
			OreType.EMERALD:
				$AnimatedSprite2D.play("6.emerald")
			OreType.AMBER:
				$AnimatedSprite2D.play("7.amber")
			OreType.IRON:
				$AnimatedSprite2D.play("8.iron")
			OreType.AMETHYST:
				$AnimatedSprite2D.play("9.amethyst")

func _physics_process(_delta):
	if is_destroyed:
		return
	
	take_damage()

func take_damage():
	if player_in_range and global.player_cur_attack == true:
		if can_take_damage:
			health -= global.player_attack_damage
			can_take_damage = false
			
			print(get_ore_name(), " health: ", health, "/", max_health)
			global.show_notification(get_ore_name() + ": " + str(health) + "/" + str(max_health))
			
			# Damage cooldown
			await get_tree().create_timer(0.5).timeout
			can_take_damage = true
			
			if health <= 0:
				destroy_ore()

func destroy_ore():
	if is_destroyed:
		return
	
	is_destroyed = true
	var drops = get_ore_drops()
	
	# Add ore to inventory
	for i in range(drops):
		global.add_item(get_ore_name())
	
	# Give xp
	global.xp += get_ore_value()
	
	# Show notification
	var drop_text = str(drops) + "x " if drops > 1 else ""
	global.show_notification("Mined: " + drop_text + get_ore_name() + " (+" + str(get_ore_value()) + " xp!)")
	print("Mined ", drops, "x ", get_ore_name(), " for ", get_ore_value(), " xp!")
	
	# Hide the ore
	visible = false
	
	# Disable collision
	if $CollisionShape2D:
		$CollisionShape2D.set_deferred("disabled", true)
	if $InteractionArea/CollisionShape2D:
		$InteractionArea/CollisionShape2D.set_deferred("disabled", true)
	
	# Start respawn timer
	await get_tree().create_timer(respawn_time).timeout
	respawn_ore()

func respawn_ore():
	# Reset ore
	is_destroyed = false
	visible = true
	
	# Re-enable collision
	if $CollisionShape2D:
		$CollisionShape2D.set_deferred("disabled", false)
	if $InteractionArea/CollisionShape2D:
		$InteractionArea/CollisionShape2D.set_deferred("disabled", false)
	
	# Randomize new ore type
	randomize_ore()
	setup_sprite()
	setup_health()
	
	print("Ore respawned as: ", get_ore_name())
	global.show_notification(get_ore_name() + " respawned!")

func _on_body_entered(body):
	if body.has_method("player"):
		player_in_range = true

func _on_body_exited(body):
	if body.has_method("player"):
		player_in_range = false

func ore():
	pass
