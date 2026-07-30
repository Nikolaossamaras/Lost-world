extends CanvasLayer

func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	$Panel/menu.pressed.connect(_on_menu_pressed)
	$Panel/continue.pressed.connect(_on_continue_pressed)

func _input(event):
	if event.is_action_pressed("pause"):
		toggle_pause()
	
	# Allow saving while paused
	if event.is_action_pressed("save") and visible:
		save_while_paused()

func toggle_pause():
	if visible:
		resume_game()
	else:
		pause_game()

func pause_game():
	visible = true
	get_tree().paused = true
	print("Game paused")

func resume_game():
	visible = false
	get_tree().paused = false
	print("Game resumed")

func _on_continue_pressed():
	resume_game()

func _on_menu_pressed():
	# Go to main menu
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")

func save_while_paused():
	# Get the player (parent node)
	var player = get_parent()
	if player and player.has_method("save_game_data"):
		player.save_game_data()
		print("Game saved while paused!")
