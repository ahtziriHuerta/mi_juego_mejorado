extends Area2D

@export var speed = 600

func _process(delta):
	position.x += speed * delta

func _on_body_entered(body):
	if body.is_in_group("mobs"):
		body.queue_free()
		queue_free()
