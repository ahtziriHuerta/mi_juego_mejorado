extends Node

@export var mob_scene: PackedScene
@export var powerup_scene: PackedScene

var score = 0
var lives = 4


# -------------------------------------------------
# READY
# -------------------------------------------------
func _ready():
	# Esto permite que este script siga ejecutándose aunque el resto del juego esté quieto
	process_mode = Node.PROCESS_MODE_ALWAYS 
	$Player.player_died.connect(_on_player_died)
	
	

func _on_hud_start_game():
	print("START PRESIONADO")
	new_game()

# -------------------------------- -----------------
# NUEVO JUEGO
# -------------------------------------------------
func new_game():
	
	get_tree().call_group("mobs", "queue_free")
	get_tree().paused = false
	$HUD/PauseLabel.hide()
	$HUD.hide_message()   
	$PowerUpTimer.start()

	score = 0
	lives = 4
	$HUD.update_lives(lives)
	$HUD.update_score(score)
	

	$Music.play()
	$Player.start($StartPosition.position)
	$StartTimer.start(1.0)
	


# -------------------------------------------------
# GAME OVER
# -------------------------------------------------

func game_over():
	$ScoreTimer.stop()
	$MobTimer.stop()
	$Music.stop()
	$DeathSound.play()
	
	# Llamamos a la nueva pantalla del HUD pasando el score actual
	$HUD.show_game_over(score)
	get_tree().call_group("powerups", "queue_free")
	$PowerUpTimer.stop()
	get_tree().paused = true


# -------------------------------------------------
# SPAWN DE ENEMIGOS
# -------------------------------------------------
func _on_MobTimer_timeout():

	var scene

	# BigMob aparece poco (1 de cada 8)
	if randi() % 8 == 0:
		scene = preload("res://BigMob.tscn")
	else:
		scene = preload("res://mob.tscn")

	var mob = scene.instantiate()

	var screen_size = get_viewport().get_visible_rect().size
	var min_y = screen_size.y * 0.35
	var max_y = screen_size.y * 0.85

	var y = randf_range(min_y, max_y)

	mob.position = Vector2(screen_size.x + 100, y)
	add_child(mob)


# -------------------------------------------------
# SCORE
# -------------------------------------------------
func _on_ScoreTimer_timeout():
	score += 1
	$HUD.update_score(score)

func _on_start_timer_timeout():
	print("START TIMER OK")
	$MobTimer.start()
	$ScoreTimer.start()




# -------------------------------------------------
# SISTEMA DE VIDAS
# -------------------------------------------------
func _on_player_died():
	lives -= 1
	$HUD.update_lives(lives)

	if lives <= 0:
		game_over()
	else:
		$Player.start($StartPosition.position)


# -------------------------------------------------
# PAUSA
# -------------------------------------------------
func _input(event):
	if event.is_action_pressed("pause_game"):
		toggle_pause()

func toggle_pause():
	# Invertimos el estado de pausa del motor
	get_tree().paused = !get_tree().paused
	
	# Si está pausado, mostramos el label. Si no, lo ocultamos.
	if get_tree().paused:
		$HUD/PauseLabel.show()
	else:
		$HUD/PauseLabel.hide()


func _on_player_health_boost():
	if lives < 4:
		lives += 1
		$HUD.update_lives(lives)
		print("Vida recuperada en Main")


func _on_power_up_timer_timeout():
	var p_up = powerup_scene.instantiate()
	
	# CAMBIO TEMPORAL: Forzamos a que siempre sea vida para probar
	p_up.type = "life" 
	
	var screen_size = get_viewport().get_visible_rect().size
	var y = randf_range(screen_size.y * 0.35, screen_size.y * 0.85)
	p_up.position = Vector2(screen_size.x + 50, y)
	add_child(p_up)
