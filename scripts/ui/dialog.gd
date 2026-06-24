extends Node2D

@onready var dialog_trigger: Area2D = $DialogTrigger
@onready var dialogscreen: CanvasLayer = $dialogscreen
@onready var camera_2d: Camera2D = $Camera2D
@onready var tween:= create_tween() 
@onready var player: CharacterBody2D = $Player


var player_in_zone := false
var dialog_visible := false

func _process(delta):
	camera_2d.position = camera_2d.position.lerp(player.position, 0.1)
	
	
	if player_in_zone and Input.is_action_just_pressed("talk"):
		
		if not dialog_visible:
			dialog_visible = true
			dialogscreen.visible = true
			signalBus.emit_signal("display_dialog", "miles_intro")
			print("yap")
		elif dialog_visible:
			signalBus.emit_signal("display_dialog", "next")
			print("yapsome more")
			
		
#check of player in praat area ise
func _on_dialog_trigger_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_in_zone = true
		print("player in area")
	
func _on_dialog_trigger_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_in_zone = false
		dialogscreen.visible = false
		camera_2d.enabled=true
		
		print("player exits")
