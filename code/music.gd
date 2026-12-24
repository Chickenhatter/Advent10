extends Node2D

@onready var mplayer = $AudioStreamPlayer2D
@onready var plyer = $"../Player"
var bars = 32
var step = 1152.0/bars
var hrzstep = 9600/bars
var barholder : Array[ColorRect]  = []
var polypoints = []
var spectrum = AudioEffectSpectrumAnalyzerInstance
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spectrum = AudioServer.get_bus_effect_instance(AudioServer.get_bus_index("Visual"), 0)
	for i in bars:
		var bar = ColorRect.new()
		bar.position = Vector2(i*step-280,0)
		add_child(bar)
		barholder.append(bar)
	
	for i in bars:
		var bar = ColorRect.new()
		bar.position = Vector2(i*step-240,20)
		bar.rotation_degrees = 180
		add_child(bar)
		barholder.append(bar)
	
	for i in bars:
		var bar = ColorRect.new()
		bar.position = plyer.position
		bar.rotation_degrees = (360.0/bars) * (i-1) -90
		add_child(bar)
		barholder.append(bar)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_x"):
		if (mplayer.stream_paused) == true:
			mplayer.stream_paused = false
		else:
			mplayer.stream_paused = true
	
	for i in bars:
		#le not mine
		
		var mag = spectrum.get_magnitude_for_frequency_range(i * hrzstep, (i + 1) * hrzstep).length()
		var h = clamp(60 + linear_to_db(mag), 1, 60) * 8
		var w = max(1.0, step * 0.75)
		barholder[i].size = Vector2(w, h)
		barholder[i].position.y = 0
		barholder[i+bars].size = Vector2(w, h)
		barholder[i+bars].position.y =  630
		h = clamp(60 + linear_to_db(mag), 1, 60) * 4
		barholder[i+bars+bars].size = Vector2(w, h)
		barholder[i+bars+bars].global_position = $"../Player".global_position
		polypoints.append(Vector2(h * cos((i - 1) * (TAU / bars)),h * sin((i - 1) * (TAU / bars))))
	$"../Player/CollisionPolygon2D".polygon = polypoints
	polypoints.clear()


func _on_button_pressed() -> void:
	$FileDialog.popup_centered(Vector2i(700, 500))
	$Button.release_focus()
	$Button.position = Vector2(1000,1000)


func _on_file_dialog_file_selected(path: String) -> void:
	print(path)
	var file = FileAccess.open(path, FileAccess.READ)
	if file != null:
		$"../Player".musicthere = true
	var stream = AudioStreamMP3.new()
	stream.data = file.get_buffer(file.get_length())
	mplayer.stream = stream
	#$Node2D/AudioStreamPlayer.stream = stream
	mplayer.play()
	await get_tree().process_frame
	mplayer.stream_paused = true
