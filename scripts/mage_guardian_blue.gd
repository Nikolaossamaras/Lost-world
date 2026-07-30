extends CharacterBody2D

var player_in_range = false
var player = null

# Shop items - [name, price]
# Row 1
var item1_name = "Max Mana +25"
var item1_price = 30
var item2_name = "Max Mana +50"
var item2_price = 50

# Row 2
var item3_name = "Projectile Spell"
var item3_price = 75
var item4_name = "Projectile Damage +"
var item4_price = 60

# Row 3
var item5_name = "Mana Regen +"
var item5_price = 100

func _ready():
	$InteractionArea.body_entered.connect(_on_body_entered)
	$InteractionArea.body_exited.connect(_on_body_exited)
	$ShopUI.visible = false
	$ShopUI.process_mode = Node.PROCESS_MODE_ALWAYS
	$animation.play("idle")
	
	# Connect shop buttons - Row 1
	$ShopUI/Panel/VBoxContainer/HBoxContainer/Button.pressed.connect(_on_item1_pressed)
	$ShopUI/Panel/VBoxContainer/HBoxContainer/Button2.pressed.connect(_on_item2_pressed)
	
	# Connect shop buttons - Row 2
	$ShopUI/Panel/VBoxContainer/HBoxContainer2/Button.pressed.connect(_on_item3_pressed)
	$ShopUI/Panel/VBoxContainer/HBoxContainer2/Button2.pressed.connect(_on_item4_pressed)
	
	# Connect shop buttons - Row 3
	$ShopUI/Panel/VBoxContainer/Button.pressed.connect(_on_item5_pressed)
	
	# Connect close button
	$ShopUI/Panel/VBoxContainer/CloseButton.pressed.connect(close_shop)
	
	update_shop_buttons()

func _input(event):
	if event.is_action_pressed("interaction") and player_in_range:
		if $ShopUI.visible:
			close_shop()
		else:
			open_shop()

func _on_body_entered(body):
	if body.has_method("player"):
		player_in_range = true
		player = body

func _on_body_exited(body):
	if body.has_method("player"):
		player_in_range = false
		player = null

func open_shop():
	$ShopUI.visible = true
	get_tree().paused = true
	update_shop_buttons()
	update_coins_label()

func close_shop():
	$ShopUI.visible = false
	get_tree().paused = false

func update_shop_buttons():
	# Row 1
	$ShopUI/Panel/VBoxContainer/HBoxContainer/Button.text = item1_name + " - " + str(item1_price) + "c"
	$ShopUI/Panel/VBoxContainer/HBoxContainer/Button2.text = item2_name + " - " + str(item2_price) + "c"
	
	# Row 2
	if global.has_projectile:
		$ShopUI/Panel/VBoxContainer/HBoxContainer2/Button.text = "SOLD OUT"
	else:
		$ShopUI/Panel/VBoxContainer/HBoxContainer2/Button.text = item3_name + " - " + str(item3_price) + "c"
	$ShopUI/Panel/VBoxContainer/HBoxContainer2/Button2.text = item4_name + " - " + str(item4_price) + "c"
	
	# Row 3
	$ShopUI/Panel/VBoxContainer/Button.text = item5_name + " - " + str(item5_price) + "c"

func update_coins_label():
	$ShopUI/Panel/HBoxContainer/CoinsLabel.text = "Coins: " + str(global.coins)

func _on_item1_pressed():
	buy_item(item1_name, item1_price)

func _on_item2_pressed():
	buy_item(item2_name, item2_price)

func _on_item3_pressed():
	buy_item(item3_name, item3_price)

func _on_item4_pressed():
	buy_item(item4_name, item4_price)

func _on_item5_pressed():
	buy_item(item5_name, item5_price)

func buy_item(item_name, price):
	if global.coins >= price:
		match item_name:
			"Max Mana +25":
				global.coins -= price
				global.max_mana += 25
				global.mana += 25
				global.show_notification("Max Mana increased by 25!")
				print("Max Mana now: ", global.max_mana)
			"Max Mana +50":
				global.coins -= price
				global.max_mana += 50
				global.mana += 50
				global.show_notification("Max Mana increased by 50!")
				print("Max Mana now: ", global.max_mana)
			"Projectile Spell":
				if global.has_projectile:
					global.show_notification("Already owned!")
					return
				global.coins -= price
				global.has_projectile = true
				global.show_notification("Projectile Spell acquired! Press E to shoot!")
				print("Projectile spell unlocked!")
			"Projectile Damage +":
				global.coins -= price
				global.projectile_damage += 10
				global.show_notification("Projectile damage +10!")
				print("Projectile damage now: ", global.projectile_damage)
			"Mana Regen +":
				global.coins -= price
				global.mana_regen += 1
				global.show_notification("Mana regeneration increased!")
				print("Mana Regen now: ", global.mana_regen)
		
		update_shop_buttons()
		update_coins_label()
	else:
		global.show_notification("Not enough coins!")
		print("Not enough coins!")
