extends CanvasLayer

# Signals
signal dialogue_started
signal dialogue_ended

# Node references
@onready var dialogue_panel = $DialoguePanel
@onready var npc_name_label = $DialoguePanel/MarginContainer/VBoxContainer/NPCNameLabel
@onready var dialogue_label = $DialoguePanel/MarginContainer/VBoxContainer/DialogueLabel
@onready var choices_container = $DialoguePanel/MarginContainer/VBoxContainer/ChoicesContainer
@onready var continue_button = $DialoguePanel/MarginContainer/VBoxContainer/ContinueButton

# Dialogue data
var dialogue_data = {}
var current_dialogue_id = ""
var current_npc_name = ""
var is_dialogue_active = false

# Typewriter effect
var typewriter_enabled = true
var typewriter_speed = 0.03
var full_text = ""
var current_text = ""
var typewriter_index = 0
var typewriter_timer = 0.0
var is_typing = false

func _ready():
	dialogue_panel.visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	continue_button.pressed.connect(_on_continue_pressed)
	load_dialogue_data()

func _process(delta):
	if is_typing:
		typewriter_timer += delta
		if typewriter_timer >= typewriter_speed:
			typewriter_timer = 0.0
			if typewriter_index < full_text.length():
				typewriter_index += 1
				dialogue_label.text = full_text.substr(0, typewriter_index)
			else:
				is_typing = false
				show_choices_or_continue()

func load_dialogue_data():
	dialogue_data = {
		"villager_start": {
			"npc": "Old Villager",
			"text": "Psst... traveler! Come closer. I have something important to tell you.",
			"choices": [
				{"text": "What is it?", "next": "villager_rumor"},
				{"text": "I don't have time for this.", "next": "villager_dismiss"}
			]
		},
		"villager_rumor": {
			"npc": "Old Villager",
			"text": "There's a rumor... deep in the forest, beyond the old oak tree, people have seen a creature of the night. A vampire!",
			"choices": [
				{"text": "A vampire? Tell me more!", "next": "villager_details"},
				{"text": "That's just a fairy tale.", "next": "villager_doubt"},
				{"text": "I'll investigate this.", "next": "villager_accept"}
			]
		},
		"villager_details": {
			"npc": "Old Villager",
			"text": "Three villagers have gone missing this month. All last seen heading into the forest at dusk. One survivor came back pale as snow, with two marks on his neck...",
			"choices": [
				{"text": "Where exactly in the forest?", "next": "villager_location"},
				{"text": "This is too dangerous for me.", "next": "villager_scared"}
			]
		},
		"villager_location": {
			"npc": "Old Villager",
			"text": "Follow the river north until you see the dead trees. There's an old abandoned chapel there. That's where the creature dwells. But beware... only go during daylight!",
			"choices": [
				{"text": "I'll destroy this monster.", "next": "villager_hero"},
				{"text": "Thank you for the warning.", "next": "villager_thanks"}
			]
		},
		"villager_hero": {
			"npc": "Old Villager",
			"text": "Bless you, brave soul! Take this garlic and wooden stake. You'll need them. May the light protect you!",
			"next": "end",
			"give_items": ["Garlic", "Wooden Stake"]
		},
		"villager_thanks": {
			"npc": "Old Villager",
			"text": "Be careful out there, traveler. The forest is not safe anymore.",
			"next": "end"
		},
		"villager_doubt": {
			"npc": "Old Villager",
			"text": "Fairy tale? Tell that to the families who lost their loved ones! You'll see... you'll all see!",
			"next": "end"
		},
		"villager_accept": {
			"npc": "Old Villager",
			"text": "You would do that? Thank you! Head north into the forest. Look for the abandoned chapel. But please, be careful!",
			"next": "end"
		},
		"villager_dismiss": {
			"npc": "Old Villager",
			"text": "Hmph! Fine, ignore the warnings. But don't come crying to me when the vampire finds you!",
			"next": "end"
		},
		"villager_scared": {
			"npc": "Old Villager",
			"text": "I understand. Not everyone can face such darkness. Stay safe in the village, friend.",
			"next": "end"
		}, 
		
		# ============ MAGIC SHOP DIALOGUE ============
		"magic_shop_start": {
			"npc": "Arcane Merchant",
			"text": "Welcome to my humble shop of arcane wonders! I sell magical upgrades and powerful spells.",
			"choices": [
				{"text": "Open Store", "next": "magic_shop_open"},
				{"text": "Goodbye", "next": "end"}
			]
		},
		"magic_shop_open": {
			"npc": "Arcane Merchant",
			"text": "Browse my wares carefully, traveler. Each spell and upgrade is crafted with ancient magic.",
			"next": "end",
			"open_shop": "magic_shop"
		}
	}


func start_dialogue(dialogue_id: String):
	if dialogue_data.has(dialogue_id):
		is_dialogue_active = true
		current_dialogue_id = dialogue_id
		dialogue_panel.visible = true
		get_tree().paused = true
		emit_signal("dialogue_started")
		show_dialogue(dialogue_id)

func show_dialogue(dialogue_id: String):
	if not dialogue_data.has(dialogue_id):
		end_dialogue()
		return
	
	var dialogue = dialogue_data[dialogue_id]
	current_dialogue_id = dialogue_id
	
	# Set NPC name
	if dialogue.has("npc"):
		npc_name_label.text = dialogue["npc"]
		npc_name_label.visible = true
	else:
		npc_name_label.visible = false
	
	# Clear previous choices
	clear_choices()
	continue_button.visible = false
	
	# Set dialogue text with typewriter effect
	full_text = dialogue["text"]
	if typewriter_enabled:
		dialogue_label.text = ""
		typewriter_index = 0
		typewriter_timer = 0.0
		is_typing = true
	else:
		dialogue_label.text = full_text
		show_choices_or_continue()

func show_choices_or_continue():
	var dialogue = dialogue_data[current_dialogue_id]
	
	# Check if there are choices
	if dialogue.has("choices") and dialogue["choices"].size() > 0:
		show_choices(dialogue["choices"])
	else:
		# No choices, show continue button
		continue_button.visible = true

func show_choices(choices: Array):
	clear_choices()
	
	for i in range(choices.size()):
		var choice = choices[i]
		var button = Button.new()
		button.text = choice["text"]
		button.pressed.connect(_on_choice_pressed.bind(choice["next"]))
		choices_container.add_child(button)

func clear_choices():
	for child in choices_container.get_children():
		child.queue_free()

func _on_choice_pressed(next_id: String):
	# Check for items to give
	if dialogue_data.has(current_dialogue_id):
		var current = dialogue_data[current_dialogue_id]
		if current.has("give_items"):
			for item in current["give_items"]:
				if global.has_method("add_item"):
					global.add_item(item)
				global.show_notification("Received: " + item)
	
	if next_id == "end":
		end_dialogue()
	else:
		show_dialogue(next_id)

func _on_continue_pressed():
	if is_typing:
		# Skip typewriter effect
		is_typing = false
		dialogue_label.text = full_text
		show_choices_or_continue()
		return
	
	var dialogue = dialogue_data[current_dialogue_id]
	
	# Check for items to give
	if dialogue.has("give_items"):
		for item in dialogue["give_items"]:
			if global.has_method("add_item"):
				global.add_item(item)
			global.show_notification("Received: " + item)
	
	if dialogue.has("next"):
		if dialogue["next"] == "end":
			end_dialogue()
		else:
			show_dialogue(dialogue["next"])
	else:
		end_dialogue()

func end_dialogue():
	is_dialogue_active = false
	dialogue_panel.visible = false
	get_tree().paused = false
	clear_choices()
	emit_signal("dialogue_ended")

func skip_typewriter():
	if is_typing:
		is_typing = false
		dialogue_label.text = full_text
		show_choices_or_continue()
