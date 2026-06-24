extends Control

@export_file("*json") var scene_text_file: String


var selected_text = []
var scene_text = {}
var in_progress: bool = false

@onready var label: Label = $Label
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var dialog_box: PanelContainer = $"dialog box"

var miles_expressions = {
	"happy": preload("res://art/dialoge_art/character_Miles_expression_neutral.png"),
	"neutral": preload("res://art/dialoge_art/expressions_0002_Laagsamenstelling-3.png"),
	"confused": preload("res://art/dialoge_art/character 1#.png")
}

func _ready():
	dialog_box.visible = false
	scene_text = load_scene_text()
	signalBus.connect("display_dialog", Callable(self, "on_display_dialog"))

func _input(event):
	if in_progress and Input.is_action_just_pressed("talk"):
		next_line()
		print("yap some more")
		
func load_scene_text():
	if FileAccess.file_exists(scene_text_file):
		var file = FileAccess.open(scene_text_file, FileAccess.READ)
		var json = JSON.new()
		json.parse(file.get_as_text())
		return json.get_data()
		
func set_expression(expression_name: String):
		animated_sprite_2d.play(expression_name)
		print("Playing expression: ", expression_name)
			
func next_line():
	if selected_text.is_empty():
		end_dialog()
		return
		
	var current_line = selected_text.pop_front()

	if current_line is Dictionary:
		label.text = current_line.get("text","")
		if current_line.has("expression"):
				animated_sprite_2d.play(current_line["expression"])
	else:
		label.text = str(current_line)

func end_dialog():
	label.text = ""
	dialog_box.visible = false
	in_progress = false
	get_tree().paused = false
	
func start_dialog(text_key: String):
	if not scene_text.has(text_key):
		print("Warning: Dialog key '", text_key, "' not found")
		return
	
	dialog_box.visible = true
	in_progress = true
	selected_text = scene_text[text_key].duplicate()
	next_line()

func on_display_dialog(text_key: String):
	match text_key:
		"", "finish":
			end_dialog()
		"next":
			if in_progress:
				next_line()
		_:
			if in_progress:
				next_line()
			else:
				start_dialog(text_key)
