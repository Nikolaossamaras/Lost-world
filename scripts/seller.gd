extends CharacterBody2D
var player: CharacterBody2D = null
var shop_open = false
var current_item = 0

var items = ["Sword 1", "Sword 2"]
var prices = [10, 17]

func _ready():
	$ShopUI.visible = false
	$ShopUI.process_mode = Node.PROCESS_MODE_ALWAYS
	$ShopUI/Panel/CloseButton.pressed.connect(close_shop)
	$ShopUI/Panel/buy.pressed.connect(buy_item)
	$ShopUI/Panel/next_right.pressed.connect(next_item)
	$ShopUI/Panel/next_left.pressed.connect(previous_item)
	update_item_display()

func _on_buy_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("player entered")
		player = body

func _on_buy_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		print("player exited")
		player = null
		if shop_open:
			close_shop()

func _input(event):
	if event.is_action_pressed("interaction"):
		if shop_open:
			close_shop()
		elif player != null:
			open_shop()

func open_shop():
	shop_open = true
	$ShopUI.visible = true
	update_item_display()
	get_tree().paused = true

func close_shop():
	shop_open = false
	$ShopUI.visible = false
	get_tree().paused = false

func buy_item():
	var item = items[current_item]
	var price = prices[current_item]
	
	if global.has_item(item):
		print("You already own " + item)
	elif global.coins < price:
		print("Not enough coins! You need " + str(price) + " coins.")
	else:
		global.coins -= price
		global.add_item(item)
		global.show_notification(item + " purchased!")
		print("The " + item + " is bought for " + str(price) + " coins")
		update_item_display()

func next_item():
	current_item += 1
	if current_item >= items.size():
		current_item = 0
	update_item_display()

func previous_item():
	current_item -= 1
	if current_item < 0:
		current_item = items.size() - 1
	update_item_display()

func update_item_display():
	$ShopUI/Panel/Label2.text = items[current_item]
	$ShopUI/PriceLabel.text = str(prices[current_item]) + " coins"
	$ShopUI/CoinsLabel.text = "Your coins: " + str(global.coins)
