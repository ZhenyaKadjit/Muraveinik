extends Node2D

signal hill_clicked

var bounce := 0.0

func _ready():
	position = Vector2(700, 430)

func _process(delta):
	bounce = lerp(bounce, 0.0, delta * 8.0)
	queue_redraw()

func _draw():
	var base_color = Color("6d3f1f")
	var dark_color = Color("4b2a12")
	
	var radius = 130 + bounce
	
	draw_circle(Vector2.ZERO, radius, base_color)
	draw_circle(Vector2(0, -20), radius * 0.7, dark_color)
	
	for i in range(18):
		var x = randf_range(-90, 90)
		var y = randf_range(-60, 60)
		draw_circle(Vector2(x, y), 4, Color.BLACK)

func _input(event):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var local = to_local(event.position)
			
			if local.length() < 140:
				bounce = 12
				hill_clicked.emit()
