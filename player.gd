extends Area2D

# 1. Definimos las señales (Cambiamos 'hit' por 'was_hit' para evitar conflictos con la función)
signal was_hit
signal player_died
signal health_boost

@export var projectile_scene: PackedScene
@export var speed = 400 
var screen_size 
var invulnerable = false
var has_shield = false

func _ready():
	screen_size = get_viewport_rect().size
	$AnimatedSprite2D.animation = "right"
	hide()

func _process(delta):
	var velocity = Vector2.ZERO 
	
	if Input.is_action_pressed(&"move_right"):
		velocity.x += 1
	if Input.is_action_pressed(&"move_left"):
		velocity.x -= 1
	if Input.is_action_pressed(&"move_down"):
		velocity.y += 1
	if Input.is_action_pressed(&"move_up"):
		velocity.y -= 1

	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
	
	if Input.is_action_just_pressed("ui_accepts"):
		shoot()

	# Movimiento y límites
	position += velocity * delta
	var min_y = screen_size.y * 0.35
	var max_y = screen_size.y * 0.85
	position.x = clamp(position.x, 0, screen_size.x)
	position.y = clamp(position.y, min_y, max_y)
	
	# Animaciones según dirección
	if velocity.x > 0:
		$AnimatedSprite2D.animation = &"right"
	elif velocity.x < 0:
		$AnimatedSprite2D.animation = &"left"
	elif velocity.y > 0:
		$AnimatedSprite2D.animation = &"down"
	elif velocity.y < 0:
		$AnimatedSprite2D.animation = &"up"

func start(pos):
	position = pos
	rotation = 0
	show()
	set_process(true)
	$CollisionShape2D.set_deferred("disabled", false)
	$AnimatedSprite2D.animation = "right"
	$AnimatedSprite2D.stop()
	
	# Efecto de parpadeo al iniciar
	invulnerable = true
	blink()
	await get_tree().create_timer(1.5).timeout
	invulnerable = false

func blink():
	for i in 6:
		visible = false
		await get_tree().create_timer(0.1).timeout
		visible = true
		await get_tree().create_timer(0.1).timeout

# 2. Función hit corregida (sin conflicto con señal)
func hit():
	if invulnerable:
		return
		
	$CollisionShape2D.set_deferred("disabled", true)
	hide()
	player_died.emit() # Usamos la señal correcta para avisar al Main

# 3. Detección de colisiones limpia
func _on_area_entered(area):
	if area.is_in_group("mobs"):
		hit()

func shoot():
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		projectile.position = position
		get_parent().add_child(projectile)
		
		# Efecto visual de disparo
		$ShootParticles.restart() # Reinicia el ciclo de partículas
		$ShootParticles.emitting = true # Lanza el fogonazo

# 4. Función para que el PowerUp nos cure
func add_life():
	health_boost.emit() # Avisamos al Main para que sume la vida
