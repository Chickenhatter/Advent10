extends CharacterBody2D

signal died
#a signal that we can send to other nodes, or to this node- this lets the main scene know santa has crashed

const SPEED = 250.0
#how fast santa flies forwards. change me!!

const GRAVITY = 1500.0
#how strongly santa gets pulled down

const FLAP_STRENGTH = -500.0
#negative because UP is negative y in godot (i know, it's weird)
var polypoints = [Vector2(0,0),Vector2(10,0),Vector2(0,10)]

var started = false
var musicthere = false
var paused = false
var storey = 0
#we're gonna wait for the very first jump before anything moves, so you have time to get ready

var alive = true

func _physics_process(delta: float) -> void:
	if musicthere == false:
		paused = true
	else:
		if Input.is_action_just_pressed('ui_x'):
			if paused == false:
				paused = true
				storey = velocity.y
			else:
				paused = false
				velocity.y = storey
	if not alive:
		return
		#if we're dead, don't do anything at all
	if (musicthere == true) and (paused == false):
		if Input.is_action_just_pressed("jump"):
			velocity.y = FLAP_STRENGTH
			started = true
		#we SET the y velocity here instead of adding to it, so all of the jumps seem the same

	if not started:
		return
	if paused == false:
		velocity.x = SPEED
		velocity.y += GRAVITY * delta
		storey = 0
	else:
		velocity.x = 0
		velocity.y = 0
	#gravity adds to our downwards speed every single frame
	move_and_slide()

	#tilt santa's sprite up when he jumps and down when he falls
	#(we rotate the sprite and not the whole player, otherwise our collision shape would spin too!)
	$Sprite2D.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8)

	if get_slide_collision_count() > 0:
		die()
		#move_and_slide keeps count of everything santa bumped into this frame.
		#if that number isn't zero, he hit something

func die() -> void:
	alive = false
	died.emit()
