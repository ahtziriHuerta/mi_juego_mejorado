extends Area2D

@export var speed = 150
var growth = 0.2

func _ready():
	$AnimatedSprite2D.play("walk")

func _process(delta):
	position.x -= speed * delta

func _on_area_entered(area, _extra = null):

	if area.is_in_group("bullets"):
		area.queue_free()

		scale += Vector2(growth, growth)
		print("creció:", scale)

	if area.is_in_group("player"):
		area.emit_signal("player_died")
