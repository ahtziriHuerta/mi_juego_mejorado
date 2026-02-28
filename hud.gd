extends CanvasLayer
signal start_game

func show_message(text):
	$MessageLabel.text = text
	$MessageLabel.show()
	$MessageTimer.start()




func update_score(score):
	$ScoreLabel.text = str(score)


func _on_StartButton_pressed(_extra = null):
	$GameOverPanel.hide() # O el nombre exacto de tu panel
	$StartButton.hide()
	start_game.emit()


func _on_MessageTimer_timeout():
	$MessageLabel.hide()

@export var heart_texture: Texture2D

func update_lives(lives):
	print("Textura:", heart_texture)
	var container = $LivesContainer
	for child in container.get_children():
		child.queue_free()
	for i in range(lives):
		var heart = TextureRect.new()
		heart.texture = heart_texture
		heart.custom_minimum_size = Vector2(22,22)
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		container.add_child(heart)

	
func hide_message():
	$MessageLabel.hide()
	$StartButton.hide()
	


func _ready():
	$PauseLabel.visible = false
	$GameOverPanel.hide()

func show_pause(is_visible: bool): # Cambiamos el nombre aquí
	$PauseLabel.visible = is_visible # Y aquí
	
	
func show_game_over(final_score):
	$GameOverPanel.show() 
	# Agregamos "GameOverPanel/" antes del nombre
	$GameOverPanel/MessageLabel.text = "¡FIN DEL JUEGO!"
	$GameOverPanel/FinalScoreLabel.text = "Puntos: " + str(final_score)
	
	await get_tree().create_timer(2.0).timeout
	$StartButton.show()
	
