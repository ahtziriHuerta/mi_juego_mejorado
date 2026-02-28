extends Area2D

@export var speed = 250

func _process(delta):
	position.x -= speed * delta
	
func _ready():
	var animations = ["swim", "walk", "hurt"]
	$AnimatedSprite2D.animation = animations.pick_random()
	$AnimatedSprite2D.play()

func _on_area_entered(area, _extra = null):

	if area.is_in_group("bullets"):
		area.queue_free()   # destruye bala
		queue_free()        # destruye enemigo

	if area.is_in_group("player"):
		area.emit_signal("player_died")
