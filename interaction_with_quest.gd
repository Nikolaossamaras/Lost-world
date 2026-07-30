extends CharacterBody2D
var quest_open = false
var player = null

func _ready() -> void:
	$QuestBoardUi.visible = false
	$QuestBoardUi.process_mode = Node.PROCESS_MODE_ALWAYS
	$QuestBoardUi/Panel/CloseButton.pressed.connect(close_quest)
	
	# Connect quest buttons
	$QuestBoardUi/Panel/Goblins.pressed.connect(_on_goblins_pressed)
	$QuestBoardUi/Panel/slimes.pressed.connect(_on_slimes_pressed)
	$QuestBoardUi/Panel/vampires.pressed.connect(_on_vampires_pressed)
	$QuestBoardUi/Panel/Orcs.pressed.connect(_on_orcs_pressed)

func _on_interaction_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("the player has entered the area for quests!!!")
		player = body

func _on_interaction_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		print("the player has exited the area for quests!!!")
		player = null 

func _input(event):
	if event.is_action_pressed("interaction"):
		if quest_open:
			close_quest()
		elif player != null:
			open_quest()

func open_quest():
	quest_open = true
	$QuestBoardUi.visible = true
	get_tree().paused = true

func close_quest():
	quest_open = false
	$QuestBoardUi.visible = false
	get_tree().paused = false

func _on_goblins_pressed():
	global.active_quest = "Goblins"
	global.quest_target = 5  # Kill 5 goblins
	global.quest_progress = 0
	global.show_notification("Quest: Kill 5 Goblins")
	print("Quest accepted: Goblins")
	close_quest()

func _on_slimes_pressed():
	global.active_quest = "Slimes"
	global.quest_target = 5  # Kill 5 slimes
	global.quest_progress = 0
	global.show_notification("Quest: Kill 5 Slimes")
	print("Quest accepted: Slimes")
	close_quest()

func _on_vampires_pressed():
	global.active_quest = "Vampires"
	global.quest_target = 1  # Kill 3 vampires
	global.quest_progress = 0
	global.show_notification("Quest: Kill 1 Vampires")
	print("Quest accepted: Vampires")
	close_quest()

func _on_orcs_pressed():
	global.active_quest = "Orcs"
	global.quest_target = 3  # Kill 3 orcs
	global.quest_progress = 0
	global.show_notification("Quest: Kill 3 Orcs")
	print("Quest accepted: Orcs")
	close_quest()
