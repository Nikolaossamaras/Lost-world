extends Node2D

func _ready() -> void:
	global.current_scene = "city"
	if global.left_taverna:
		$"y-sort/player".position.x = global.player_exit_taverna_posx
		$"y-sort/player".position.y = global.player_exit_taverna_posy
		global.left_taverna = false
	if global.left_guild:
		$"y-sort/player".position.x = global.player_exit_guild_posx
		$"y-sort/player".position.y = global.player_exit_guild_posy
		global.left_guild= false
		
	if global.left_3_rd_house:
		$"y-sort/player".position.x = global.player_exit_3_rd_house_posx
		$"y-sort/player".position.y = global.player_exit_3_rd_house_posy
		global.left_3_rd_house = false
	
	

@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	change_scenes()


	
func _on_enter_exit_3house_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		global.current_scene = "3_rd_house"
		get_tree().call_deferred("change_scene_to_file", "res://3_rd_house.tscn")
		
func _on_city_exit_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		global.transition_scene = true
		get_tree().change_scene_to_file("res://scenes/world.tscn")

func _on_city_exit_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		global.transition_scene = false

func change_scenes():
	if global.transition_scene:
		if global.current_scene == "city":
			get_tree().change_scene_to_file("res://scenes/world.tscn")
			global.left_city = true
			global.finish_changescenes()
