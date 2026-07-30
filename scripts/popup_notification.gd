extends CanvasLayer

func _ready():
	$PanelContainer.visible = false

func show_popup(item_name: String, icon: Texture2D = null):
	$PanelContainer/MarginContainer/HBoxContainer/Label.text = "You got a: " + item_name
	
	if icon != null:
		$PanelContainer/MarginContainer/HBoxContainer/TextureRect.texture = icon
		$PanelContainer/MarginContainer/HBoxContainer/TextureRect.visible = true
	else:
		$PanelContainer/MarginContainer/HBoxContainer/TextureRect.visible = false
	
	$PanelContainer.visible = true
	$Timer.start()





func _on_timer_timeout() -> void:
	$PanelContainer.visible = false
