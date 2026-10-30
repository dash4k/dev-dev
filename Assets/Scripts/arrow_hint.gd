extends Control

@export var arrow_texture: Texture2D:
	set(value):
		arrow_texture = value
		queue_redraw()

@export var spacing: float = 4.0:
	set(value):
		spacing = value
		queue_redraw()

@export var scroll_speed: float = 20.0

var _offset := 0.0

func _ready() -> void:
	resized.connect(queue_redraw)
	clip_contents = true

func _process(delta: float) -> void:
	if scroll_speed != 0.0 and arrow_texture:
		var step := arrow_texture.get_height() + spacing
		_offset = fposmod(_offset + scroll_speed * delta, step)
		queue_redraw()

func _draw() -> void:
	if arrow_texture == null:
		return

	# Bottom half: arrows pointing up
	_draw_half()

	# Top half: mirror vertically around the control's center line,
	# so the same drawing becomes arrows pointing down
	draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(0, -1), Vector2(0, size.y)))
	_draw_half()
	draw_set_transform_matrix(Transform2D.IDENTITY)

# Draws arrows in the bottom half of the control, clipped at the midline
func _draw_half() -> void:
	var tex_size := arrow_texture.get_size()
	var step := tex_size.y + spacing
	var mid := size.y * 0.5
	var x := (size.x - tex_size.x) * 0.5
	var y := size.y - tex_size.y - _offset

	while y > mid - tex_size.y:
		var top := maxf(y, mid)
		var bottom := minf(y + tex_size.y, size.y)
		if bottom > top:
			var dest := Rect2(x, top, tex_size.x, bottom - top)
			var src := Rect2(0, top - y, tex_size.x, bottom - top)
			draw_texture_rect_region(arrow_texture, dest, src)
		y -= step
