extends Area2D

@export var type = "life" # Puede ser "speed", "shield" o "life"


func _ready():
	# Este bloque es el que hace la magia visual
	if type == "life":
		# Lo pintamos de ROJO intenso como un corazón
		$Sprite2D.modulate = Color.RED
		# OPCIONAL: Si tienes una textura de corazón, cámbiala aquí:
		# $Sprite2D.texture = load("res://art/heart.png")
	else:
		# El de velocidad será de color CIAN (azul claro)
		$Sprite2D.modulate = Color.CYAN
		# $Sprite2D.texture = load("res://art/speed.png")
		
		
func _process(delta):
	position += Vector2(-200, 0) * delta

func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()

func _on_body_entered(body):
	if body.name == "Player":
		if type == "life":
			# Emitimos la señal de que ganamos vida, NO la de hit
			body.health_boost.emit() 
		elif type == "speed":
			body.speed += 50
		
		queue_free() # El corazón desaparece


func _on_area_entered(area, _extra = null):
	if area.name == "Player":
		area.add_life()
		
		# 1. Hacemos que el corazón sea invisible y no choque más
		hide()
		$CollisionShape2D.set_deferred("disabled", true)
		
		# 2. Reproducimos el sonido
		$HealSound.play()
	
		await $HealSound.finished
		queue_free()
