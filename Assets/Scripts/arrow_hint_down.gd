extends Control

@export var arrow_texture: Texture2D:
	set(value):
		arrow_texture = value
		_rebuild()

@export var spacing: float = 4.0:
	set(value):
		spacing = value
		_rebuild()

@export var scroll_speed: float = 20.0

var _offset := 0.0

func _ready() -> void:
	resized.connect(queue_redraw)
	clip_contents = true

func _rebuild() -> void:
	queue_redraw()

func _process(delta: float) -> void:
	if scroll_speed != 0.0 and arrow_texture:
		var step := arrow_texture.get_height() + spacing
		_offset = fposmod(_offset + scroll_speed * delta, step)
		queue_redraw()

func _draw() -> void:
	if arrow_texture == null:
		return

	draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(0, -1), Vector2(0, size.y)))

	var tex_size := arrow_texture.get_size()
	var step := tex_size.y + spacing
	var x := (size.x - tex_size.x) * 0.5
	var y := size.y - tex_size.y - _offset
	while y > -tex_size.y:
		draw_texture(arrow_texture, Vector2(x, y))
		y -= step
