extends Node

@onready var mplayer = $AudioStreamPlayer2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_x"):
		if (mplayer.stream_paused) == true:
			mplayer.stream_paused = false
		else:
			mplayer.stream_paused = true


func _on_button_pressed() -> void:
	$FileDialog.popup_centered(Vector2i(700, 500))


func _on_file_dialog_file_selected(path: String) -> void:
	print(path)
	var file = FileAccess.open(path, FileAccess.READ)
	if file != null:
		$"../Player".musicthere = true
	var stream = AudioStreamMP3.new()
	stream.data = file.get_buffer(file.get_length())
	mplayer.stream = stream
	mplayer.play()
	await get_tree().process_frame
	mplayer.stream_paused = true
