extends Area2D

var speed = 150
var damage = 15
var direction = Vector2.ZERO
var lifetime = 5.0

func _ready():
	body_entered.connect(_on_body_entered)
	
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta):
	position += direction * speed * delta
	rotation = direction.angle()

func _on_body_entered(body):
	if body.has_method("player"):
		body.health -= damage
		print("Projectile hit player for ", damage, " damage!")
		global.show_notification("Hit by projectile! -" + str(damage) + " HP")
		queue_free()
