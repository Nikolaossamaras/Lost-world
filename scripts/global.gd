extends Node
var player_cur_attack = false
var current_scene := "world"
var transition_scene = false
var target_scene := ""
var player_exit_city_posx = 161
var player_exit_city_posy = 36
var player_exit_taverna_posx = 165
var player_exit_taverna_posy = 390
var player_exit_forest_posx = 560
var player_exit_forest_posy = 120

var player_exit_guild_posx = 660
var player_exit_guild_posy = 400


var left_dungeon = false
var dungeon_exit_posx = 450
var dungeon_exit_posy = 380

var left_dungeon_entry = false
var dungeon_spawn_posx = 116
var dungeon_spawn_posy = 70


var player_start_posx = 166 
var player_start_posy = 97 

var left_city = false
var left_forest = false
var left_taverna = false
var left_guild = false
var left_deep_forest=false

var game_first_loading = true
var deep_forest_exit_posx = 420 
var deep_forest_exit_posy = 345
var coins = 100
var popup = null

var max_health = 100 


var player_attack_damage = 20
var left_3_rd_house = false
var vampire_defeated = false

var in_cutscene = false
var lifesteal_pending = false
var has_blood_blade = false
var blood_blade_equipped = false
var blood_blade_damage = 50
var blood_blade_lifesteal = 0.2  # 20% lifesteal


var mansion_spawn_x = 100
var mansion_spawn_y = 100
var deep_forest_spawn_x = 120
var deep_forest_spawn_y = 93

var health = max_health

var player_exit_dungeon_entry_posx =465
var player_exit_dungeon_entry_posy =50

var player_exit_3_rd_house_posx = 333# Change to your door position in city
var player_exit_3_rd_house_posy = 228# Change to your door position in city
var player_start_3_rd_house_posx = 50  # Change to spawn position inside house
var player_start_3_rd_house_posy = 50  # Change to spawn position inside house

var has_projectile = false
var projectile_damage = 25
var mana_regen = 1
# Skill tree bonuses
var bonus_health = 0
var bonus_attack = 0
var bonus_mana = 0
var bonus_mana_regen = 0
var bonus_movement_speed = 0
var bonus_xp_gain = 0.0  # Percentage (0.1 = 10%)
var bonus_heal_effectiveness = 0.0  # Percentage
var bonus_spell_power = 0.0  # Percentage
var bonus_coin_drop = 0.0  # Percentage
var bonus_mining_speed = 0.0  # Percentage

# Skill purchase tracking (skill_id: current_level)
var skills_purchased = {}

func apply_skill_bonuses():
	# This function recalculates all bonuses when loading a save
	# Called after loading game
	pass



var completed_quest = false
var active_quest = ""
var quest_target = 0
var quest_progress = 0
var enable_to_heal = true
var has_fireball = false
var has_shield = false


var mana = 100
var max_mana = 100
var heal_mana_cost = 25

# Add these variables at the top with your other globals
var xp = 0
var level = 0
var skill_points = 100
var xp_to_next_level = 100
var max_level = 60

@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	check_level_up()

func check_level_up():
	if level >= max_level:
		return
	
	while xp >= xp_to_next_level and level < max_level:
		level_up()

func level_up():
	if level >= max_level:
		return
	
	level += 1
	skill_points += 1
	
	# Calculate next level XP requirement (doubles each time)
	xp_to_next_level = 100 * pow(2, level)
	xp = 0
	
	# Level up bonuses
	max_health += 5
	max_mana += 5
	player_attack_damage += 2
	
	show_notification("★ LEVEL UP! ★ Level " + str(level))
	show_notification("+1 Skill Point | HP +5 | Mana +5 | Damage +2")
	print("Leveled up to level ", level, "! Skill points: ", skill_points)
	print("Stats: HP:", max_health, " Mana:", max_mana, " Damage:", player_attack_damage)
	print("Next level requires ", xp_to_next_level, " XP")

func add_xp(amount: int):
	var bonus_amount = int(amount * (1.0 + bonus_xp_gain))
	xp += bonus_amount
	
	if level < max_level:
		show_notification("+" + str(bonus_amount) + " XP (" + str(xp) + "/" + str(xp_to_next_level) + ")")
	else:
		show_notification("+" + str(bonus_amount) + " XP (MAX LEVEL)")
	
	print("Gained ", bonus_amount, " XP (", amount, " base + ", int(amount * bonus_xp_gain), " bonus)")

func complete_quest():
	if quest_progress >= quest_target:
		print("Quest completed: " + active_quest)
		active_quest = ""
		quest_target = 0
		quest_progress = 0
		return true
	return false
	
var inventory = []  # NEW: stores bought items
# Add these variables at the top if not already there
# Add this variable at the top
var save_file_path = "user://savegame.json"

# Save game function
func save_game():
	var save_data = {
		# Player stats
		"player_health": 0,  # Will be set when saving
		"player_attack_damage": player_attack_damage,
		"mana": mana,
		"max_mana": max_mana,
		"mana_regen": mana_regen,
		"heal_mana_cost": heal_mana_cost,
		# Player position and scene
		"current_scene": current_scene,
		"player_x": 0,  # Will be set when saving
		"player_y": 0,  # Will be set when saving
		
		# Inventory and items
		"inventory": inventory,
		"coins": coins,
		
		# Equipment
		"blood_blade_equipped": blood_blade_equipped,
		"has_blood_blade": has_blood_blade,
		"blood_blade_damage": blood_blade_damage,
		"blood_blade_lifesteal": blood_blade_lifesteal,
		
		# Spells
		"has_projectile": has_projectile,
		"projectile_damage": projectile_damage,
		
		# Quest progress
		"active_quest": active_quest,
		"quest_target": quest_target,
		"quest_progress": quest_progress,
		"completed_quest": completed_quest,
		
		# Boss/Enemy defeats
		"vampire_defeated": vampire_defeated,
				# Skill tree data
		"skill_points": skill_points,
		"skills_purchased": skills_purchased,
		"bonus_health": bonus_health,
		"bonus_attack": bonus_attack,
		"bonus_mana": bonus_mana,
		"bonus_mana_regen": bonus_mana_regen,
		"bonus_movement_speed": bonus_movement_speed,
		"bonus_xp_gain": bonus_xp_gain,
		"bonus_heal_effectiveness": bonus_heal_effectiveness,
		"bonus_spell_power": bonus_spell_power,
		"bonus_coin_drop": bonus_coin_drop,
		"bonus_mining_speed": bonus_mining_speed,
		"xp": xp,
		"level": level,
		"xp_to_next_level": xp_to_next_level
	}
	
	var file = FileAccess.open(save_file_path, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(save_data, "\t")
		file.store_string(json_string)
		file.close()
		print("Game saved successfully!")
		return save_data
	else:
		print("Failed to save game!")
		return null

# Load game function
func load_game():
	if not FileAccess.file_exists(save_file_path):
		print("No save file found!")
		return null
	
	var file = FileAccess.open(save_file_path, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var save_data = json.data
			
			# Load player stats
			player_attack_damage = save_data.get("player_attack_damage", 20)
			mana = save_data.get("mana", 100)
			max_mana = save_data.get("max_mana", 100)
			mana_regen = save_data.get("mana_regen", 1)
			heal_mana_cost = save_data.get("heal_mana_cost", 25)
			skill_points = save_data.get("skill_points", 0)
			skills_purchased = save_data.get("skills_purchased", {})
			bonus_health = save_data.get("bonus_health", 0)
			bonus_attack = save_data.get("bonus_attack", 0)
			bonus_mana = save_data.get("bonus_mana", 0)
			bonus_mana_regen = save_data.get("bonus_mana_regen", 0)
			bonus_movement_speed = save_data.get("bonus_movement_speed", 0)
			bonus_xp_gain = save_data.get("bonus_xp_gain", 0.0)
			bonus_heal_effectiveness = save_data.get("bonus_heal_effectiveness", 0.0)
			bonus_spell_power = save_data.get("bonus_spell_power", 0.0)
			bonus_coin_drop = save_data.get("bonus_coin_drop", 0.0)
			bonus_mining_speed = save_data.get("bonus_mining_speed", 0.0)
			xp = save_data.get("xp", 0)
			level = save_data.get("level", 0)
			xp_to_next_level = save_data.get("xp_to_next_level", 100)
			
			
			# Load inventory
			inventory = save_data.get("inventory", [])
			coins = save_data.get("coins", 0)
			
			# Load equipment
			blood_blade_equipped = save_data.get("blood_blade_equipped", false)
			has_blood_blade = save_data.get("has_blood_blade", false)
			blood_blade_damage = save_data.get("blood_blade_damage", 50)
			blood_blade_lifesteal = save_data.get("blood_blade_lifesteal", 0.2)
			
			# Load spells
			has_projectile = save_data.get("has_projectile", false)
			projectile_damage = save_data.get("projectile_damage", 25)
			
			# Load quest progress
			active_quest = save_data.get("active_quest", "")
			quest_target = save_data.get("quest_target", 0)
			quest_progress = save_data.get("quest_progress", 0)
			completed_quest = save_data.get("completed_quest", false)
			
			# Load boss defeats
			vampire_defeated = save_data.get("vampire_defeated", false)
			
			print("Game loaded successfully!")
			return save_data
		else:
			print("Failed to parse save file!")
			return null
	else:
		print("Failed to open save file!")
		return null
		
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	popup = preload("res://popup_notification.tscn").instantiate()
	add_child(popup)

func show_notification(item_name: String, icon: Texture2D = null):
	popup.show_popup(item_name, icon)

func finish_changescenes():
	if transition_scene:
		transition_scene = false
		current_scene = target_scene

func add_item(item_name: String):  # NEW: add item to inventory
	inventory.append(item_name)
	print("Added to inventory: ", item_name)

func has_item(item_name: String) -> bool:
	return inventory.has(item_name)

func remove_item(item_name: String):  # NEW: remove item from inventory
	var index = inventory.find(item_name)
	if index != -1:
		inventory.remove_at(index)
		
		
