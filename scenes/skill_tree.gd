extends CanvasLayer

# Skill data structure
var skills = {
	# Health tree (Row 1)
	"health_1": {
		"name": "Health I",
		"description": "+10 Max HP",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "health", "value": 10},
		"position": Vector2(100, 50)
	},
	"health_2": {
		"name": "Health II",
		"description": "+25 Max HP",
		"max_level": 2,
		"cost": 1,
		"requires": ["health_1"],
		"effect": {"type": "health", "value": 25},
		"position": Vector2(250, 50)
	},
	"health_3": {
		"name": "Health III",
		"description": "+50 Max HP",
		"max_level": 2,
		"cost": 1,
		"requires": ["health_2"],
		"effect": {"type": "health", "value": 50},
		"position": Vector2(400, 50)
	},
	
	# Attack tree (Row 2)
	"attack_1": {
		"name": "Attack I",
		"description": "+3 Attack Damage",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "attack", "value": 3},
		"position": Vector2(100, 130)
	},
	"attack_2": {
		"name": "Attack II",
		"description": "+7 Attack Damage",
		"max_level": 2,
		"cost": 1,
		"requires": ["attack_1"],
		"effect": {"type": "attack", "value": 7},
		"position": Vector2(250, 130)
	},
	"attack_3": {
		"name": "Attack III",
		"description": "+15 Attack Damage",
		"max_level": 2,
		"cost": 1,
		"requires": ["attack_2"],
		"effect": {"type": "attack", "value": 15},
		"position": Vector2(400, 130)
	},
	
	# Mana tree (Row 3)
	"mana_1": {
		"name": "Mana I",
		"description": "+10 Max Mana",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "mana", "value": 10},
		"position": Vector2(100, 210)
	},
	"mana_2": {
		"name": "Mana II",
		"description": "+25 Max Mana",
		"max_level": 2,
		"cost": 1,
		"requires": ["mana_1"],
		"effect": {"type": "mana", "value": 25},
		"position": Vector2(250, 210)
	},
	"mana_3": {
		"name": "Mana III",
		"description": "+50 Max Mana",
		"max_level": 2,
		"cost": 1,
		"requires": ["mana_2"],
		"effect": {"type": "mana", "value": 50},
		"position": Vector2(400, 210)
	},
	
	# Mana Regen tree (Row 4)
	"mana_regen_1": {
		"name": "Mana Regen I",
		"description": "+1 Mana/sec",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "mana_regen", "value": 1},
		"position": Vector2(100, 290)
	},
	"mana_regen_2": {
		"name": "Mana Regen II",
		"description": "+2 Mana/sec",
		"max_level": 2,
		"cost": 1,
		"requires": ["mana_regen_1"],
		"effect": {"type": "mana_regen", "value": 2},
		"position": Vector2(250, 290)
	},
	"mana_regen_3": {
		"name": "Mana Regen III",
		"description": "+3 Mana/sec",
		"max_level": 2,
		"cost": 1,
		"requires": ["mana_regen_2"],
		"effect": {"type": "mana_regen", "value": 3},
		"position": Vector2(400, 290)
	},
	
	# Movement Speed tree (Row 5)
	"speed_1": {
		"name": "Speed I",
		"description": "+5 Movement Speed",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "speed", "value": 5},
		"position": Vector2(100, 370)
	},
	"speed_2": {
		"name": "Speed II",
		"description": "+10 Movement Speed",
		"max_level": 2,
		"cost": 1,
		"requires": ["speed_1"],
		"effect": {"type": "speed", "value": 10},
		"position": Vector2(250, 370)
	},
	"speed_3": {
		"name": "Speed III",
		"description": "+15 Movement Speed",
		"max_level": 2,
		"cost": 1,
		"requires": ["speed_2"],
		"effect": {"type": "speed", "value": 15},
		"position": Vector2(400, 370)
	},
	
	# XP Gain tree (Row 6)
	"xp_1": {
		"name": "XP Gain I",
		"description": "+10% XP Gain",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "xp_gain", "value": 0.1},
		"position": Vector2(100, 450)
	},
	"xp_2": {
		"name": "XP Gain II",
		"description": "+20% XP Gain",
		"max_level": 2,
		"cost": 1,
		"requires": ["xp_1"],
		"effect": {"type": "xp_gain", "value": 0.2},
		"position": Vector2(250, 450)
	},
	"xp_3": {
		"name": "XP Gain III",
		"description": "+30% XP Gain",
		"max_level": 2,
		"cost": 1,
		"requires": ["xp_2"],
		"effect": {"type": "xp_gain", "value": 0.3},
		"position": Vector2(400, 450)
	},
	
	# Heal Effectiveness tree (Row 7)
	"heal_1": {
		"name": "Heal Power I",
		"description": "+10% Heal Effectiveness",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "heal_power", "value": 0.1},
		"position": Vector2(550, 50)
	},
	"heal_2": {
		"name": "Heal Power II",
		"description": "+20% Heal Effectiveness",
		"max_level": 2,
		"cost": 1,
		"requires": ["heal_1"],
		"effect": {"type": "heal_power", "value": 0.2},
		"position": Vector2(700, 50)
	},
	"heal_3": {
		"name": "Heal Power III",
		"description": "+30% Heal Effectiveness",
		"max_level": 2,
		"cost": 1,
		"requires": ["heal_2"],
		"effect": {"type": "heal_power", "value": 0.3},
		"position": Vector2(850, 50)
	},
	
	# Spell Power tree (Row 8)
	"spell_1": {
		"name": "Spell Power I",
		"description": "+10% Spell Damage",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "spell_power", "value": 0.1},
		"position": Vector2(550, 130)
	},
	"spell_2": {
		"name": "Spell Power II",
		"description": "+20% Spell Damage",
		"max_level": 2,
		"cost": 1,
		"requires": ["spell_1"],
		"effect": {"type": "spell_power", "value": 0.2},
		"position": Vector2(700, 130)
	},
	"spell_3": {
		"name": "Spell Power III",
		"description": "+30% Spell Damage",
		"max_level": 2,
		"cost": 1,
		"requires": ["spell_2"],
		"effect": {"type": "spell_power", "value": 0.3},
		"position": Vector2(850, 130)
	},
	
	# Coin Drop tree (Row 9)
	"coin_1": {
		"name": "Coin Drop I",
		"description": "+10% Coin Drops",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "coin_drop", "value": 0.1},
		"position": Vector2(550, 210)
	},
	"coin_2": {
		"name": "Coin Drop II",
		"description": "+20% Coin Drops",
		"max_level": 2,
		"cost": 1,
		"requires": ["coin_1"],
		"effect": {"type": "coin_drop", "value": 0.2},
		"position": Vector2(700, 210)
	},
	"coin_3": {
		"name": "Coin Drop III",
		"description": "+30% Coin Drops",
		"max_level": 2,
		"cost": 1,
		"requires": ["coin_2"],
		"effect": {"type": "coin_drop", "value": 0.3},
		"position": Vector2(850, 210)
	},
	
	# Mining Speed tree (Row 10)
	"mining_1": {
		"name": "Mining Speed I",
		"description": "+15% Mining Speed",
		"max_level": 2,
		"cost": 1,
		"requires": [],
		"effect": {"type": "mining_speed", "value": 0.15},
		"position": Vector2(550, 290)
	},
	"mining_2": {
		"name": "Mining Speed II",
		"description": "+30% Mining Speed",
		"max_level": 2,
		"cost": 1,
		"requires": ["mining_1"],
		"effect": {"type": "mining_speed", "value": 0.3},
		"position": Vector2(700, 290)
	},
	"mining_3": {
		"name": "Mining Speed III",
		"description": "+50% Mining Speed",
		"max_level": 2,
		"cost": 1,
		"requires": ["mining_2"],
		"effect": {"type": "mining_speed", "value": 0.5},
		"position": Vector2(850, 290)
	}
}

var skill_buttons = {}
var selected_skill = ""

func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	$Panel/MarginContainer/VBoxContainer/HBoxContainer/CloseButton.pressed.connect(close_skill_tree)
	$Panel/MarginContainer/VBoxContainer/HBoxContainer/StatsButton.pressed.connect(toggle_stats)
	$StatsPanel.visible = false
	$StatsPanel/MarginContainer/VBoxContainer/CloseStatsButton.pressed.connect(close_stats)
	
	create_skill_buttons()
	update_display()

func create_skill_buttons():
	for skill_id in skills.keys():
		var skill = skills[skill_id]
		var button = Button.new()
		button.text = skill["name"] + "\n0/" + str(skill["max_level"])
		button.custom_minimum_size = Vector2(120, 60)
		button.position = skill["position"]
		button.pressed.connect(_on_skill_button_pressed.bind(skill_id))
		
		$Panel/MarginContainer/VBoxContainer/ScrollContainer/SkillGrid.add_child(button)
		skill_buttons[skill_id] = button

func _input(event):
	if event.is_action_pressed("skill_tree"):
		toggle_skill_tree()

func toggle_skill_tree():
	if visible:
		close_skill_tree()
	else:
		open_skill_tree()

func open_skill_tree():
	visible = true
	get_tree().paused = true
	update_display()

func close_skill_tree():
	visible = false
	$StatsPanel.visible = false
	get_tree().paused = false

func toggle_stats():
	$StatsPanel.visible = !$StatsPanel.visible
	if $StatsPanel.visible:
		update_stats_display()

func close_stats():
	$StatsPanel.visible = false

func update_display():
	$Panel/MarginContainer/VBoxContainer/HBoxContainer/SkillPointsLabel.text = "Skill Points: " + str(global.skill_points)
	
	for skill_id in skills.keys():
		var skill = skills[skill_id]
		var button = skill_buttons[skill_id]
		var current_level = global.skills_purchased.get(skill_id, 0)
		
		# Update button text
		button.text = skill["name"] + "\n" + str(current_level) + "/" + str(skill["max_level"])
		
		# Check if can purchase
		var can_purchase = can_purchase_skill(skill_id)
		
		if current_level >= skill["max_level"]:
			# Maxed out - gray out
			button.disabled = true
			button.modulate = Color(0.5, 0.5, 0.5)
		elif can_purchase:
			# Can purchase - normal
			button.disabled = false
			button.modulate = Color(1, 1, 1)
		else:
			# Locked - red tint
			button.disabled = true
			button.modulate = Color(0.7, 0.3, 0.3)
	
	# Update description if skill selected
	if selected_skill != "":
		show_skill_description(selected_skill)

func can_purchase_skill(skill_id: String) -> bool:
	var skill = skills[skill_id]
	var current_level = global.skills_purchased.get(skill_id, 0)
	
	# Check if maxed
	if current_level >= skill["max_level"]:
		return false
	
	# Check if have skill points
	if global.skill_points < skill["cost"]:
		return false
	
	# Check requirements
	for required_skill in skill["requires"]:
		if not global.skills_purchased.has(required_skill):
			return false
		if global.skills_purchased[required_skill] < skills[required_skill]["max_level"]:
			return false
	
	return true

func _on_skill_button_pressed(skill_id: String):
	selected_skill = skill_id
	show_skill_description(skill_id)
	
	if can_purchase_skill(skill_id):
		purchase_skill(skill_id)

func show_skill_description(skill_id: String):
	var skill = skills[skill_id]
	var current_level = global.skills_purchased.get(skill_id, 0)
	
	var desc = skill["name"] + " (" + str(current_level) + "/" + str(skill["max_level"]) + ")\n\n"
	desc += skill["description"] + "\n\n"
	desc += "Cost: " + str(skill["cost"]) + " Skill Point"
	
	if skill["requires"].size() > 0:
		desc += "\n\nRequires:\n"
		for req in skill["requires"]:
			desc += "- " + skills[req]["name"] + " (Max)\n"
	
	$Panel/MarginContainer/VBoxContainer/DescriptionLabel.text = desc

func purchase_skill(skill_id: String):
	var skill = skills[skill_id]
	
	# Deduct skill points
	global.skill_points -= skill["cost"]
	
	# Increment skill level
	if not global.skills_purchased.has(skill_id):
		global.skills_purchased[skill_id] = 0
	global.skills_purchased[skill_id] += 1
	
	# Apply effect
	apply_skill_effect(skill)
	
	global.show_notification("Unlocked: " + skill["name"] + " Lv" + str(global.skills_purchased[skill_id]))
	print("Purchased skill: ", skill["name"], " Level: ", global.skills_purchased[skill_id])
	
	update_display()

func apply_skill_effect(skill: Dictionary):
	var effect_type = skill["effect"]["type"]
	var value = skill["effect"]["value"]
	
	match effect_type:
		"health":
			global.max_health += value
			global.bonus_health += value
			print("Max HP increased by ", value, " Total: ", global.max_health)
		"attack":
			global.player_attack_damage += value
			global.bonus_attack += value
			print("Attack increased by ", value, " Total: ", global.player_attack_damage)
		"mana":
			global.max_mana += value
			global.bonus_mana += value
			print("Max Mana increased by ", value, " Total: ", global.max_mana)
		"mana_regen":
			global.mana_regen += value
			global.bonus_mana_regen += value
			print("Mana Regen increased by ", value, " Total: ", global.mana_regen)
		"speed":
			global.bonus_movement_speed += value
			print("Movement Speed bonus: +", global.bonus_movement_speed)
		"xp_gain":
			global.bonus_xp_gain += value
			print("XP Gain bonus: +", int(global.bonus_xp_gain * 100), "%")
		"heal_power":
			global.bonus_heal_effectiveness += value
			print("Heal Power bonus: +", int(global.bonus_heal_effectiveness * 100), "%")
		"spell_power":
			global.bonus_spell_power += value
			print("Spell Power bonus: +", int(global.bonus_spell_power * 100), "%")
		"coin_drop":
			global.bonus_coin_drop += value
			print("Coin Drop bonus: +", int(global.bonus_coin_drop * 100), "%")
		"mining_speed":
			global.bonus_mining_speed += value
			print("Mining Speed bonus: +", int(global.bonus_mining_speed * 100), "%")

func update_stats_display():
	var stats_text = "=== TOTAL BONUSES ===\n\n"
	
	if global.bonus_health > 0:
		stats_text += "Max HP: +" + str(global.bonus_health) + "\n"
	if global.bonus_attack > 0:
		stats_text += "Attack Damage: +" + str(global.bonus_attack) + "\n"
	if global.bonus_mana > 0:
		stats_text += "Max Mana: +" + str(global.bonus_mana) + "\n"
	if global.bonus_mana_regen > 0:
		stats_text += "Mana Regen: +" + str(global.bonus_mana_regen) + "/sec\n"
	if global.bonus_movement_speed > 0:
		stats_text += "Movement Speed: +" + str(global.bonus_movement_speed) + "\n"
	if global.bonus_xp_gain > 0:
		stats_text += "XP Gain: +" + str(int(global.bonus_xp_gain * 100)) + "%\n"
	if global.bonus_heal_effectiveness > 0:
		stats_text += "Heal Power: +" + str(int(global.bonus_heal_effectiveness * 100)) + "%\n"
	if global.bonus_spell_power > 0:
		stats_text += "Spell Power: +" + str(int(global.bonus_spell_power * 100)) + "%\n"
	if global.bonus_coin_drop > 0:
		stats_text += "Coin Drops: +" + str(int(global.bonus_coin_drop * 100)) + "%\n"
	if global.bonus_mining_speed > 0:
		stats_text += "Mining Speed: +" + str(int(global.bonus_mining_speed * 100)) + "%\n"
	
	if stats_text == "=== TOTAL BONUSES ===\n\n":
		stats_text += "No bonuses yet!"
	
	$StatsPanel/MarginContainer/VBoxContainer/ScrollContainer/StatsLabel.text = stats_text
