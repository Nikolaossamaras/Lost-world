extends Area2D

var speed = 200
var damage = 25
var direction = Vector2.ZERO
var lifetime = 3.0

func _ready():
	# Apply spell power bonus
	damage = int(global.projectile_damage * (1.0 + global.bonus_spell_power))
	
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta):
	position += direction * speed * delta
	rotation = direction.angle()
	$animation.play("fly")

func _on_body_entered(body):
	if body.has_method("enemy"):
		body.health -= damage
		print("Projectile hit enemy for ", damage, " damage! Enemy health: ", body.health)
		
		if body.health <= 0:
			if body.has_method("die"):
				body.die()
		
		queue_free()
