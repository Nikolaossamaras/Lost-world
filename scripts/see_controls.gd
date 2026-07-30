extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$controls.visible=false
	process_mode = Node.PROCESS_MODE_ALWAYS
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_open_pressed() -> void:
	$controls.visible=true
	get_tree().paused = true


func _on_close_pressed() -> void:
	$controls.visible=false
	get_tree().paused = false
