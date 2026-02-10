extends Path3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	for i in range(curve.point_count -1):
		var p1 = curve.get_point_position(i)
		var p2 = curve.get_point_position(i + 1)
		DebugDraw3D.draw_arrow(p1, p2, Color.YELLOW, 0.1)

