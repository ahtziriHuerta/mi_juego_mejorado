extends Area2D

@export var speed = 600
var direction = Vector2.RIGHT

func _process(delta):
	position += direction * speed * delta

func _on_area_entered(area, _extra = null):

	if area.is_in_group("mob_normal"):
		area.queue_free()
		queue_free()

	elif area.is_in_group("big_mob"):
		queue_free()  # solo destruye la bala
