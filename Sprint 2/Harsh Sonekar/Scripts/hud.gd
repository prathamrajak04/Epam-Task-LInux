extends CanvasLayer
class_name HUD

@onready var coin_label: Label = $Root/TopLeft/CoinContainer/CoinLabel
@onready var coin_box: Control = $Root/TopLeft/CoinContainer
@onready var pause_button: TextureButton = $Root/TopRight/PauseButton
@onready var toast_container: Control = $Root/ToastCenter
@onready var toast_label: Label = $Root/ToastCenter/ToastBanner/ToastLabel
@onready var toast_banner: TextureRect = $Root/ToastCenter/ToastBanner
@onready var pause_menu: Control = $PauseMenu

var toast_tween: Tween

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Hide toast initially
	if toast_container:
		toast_container.modulate.a = 0.0
		toast_container.scale = Vector2(0.8, 0.8)
	
	if pause_button:
		pause_button.pressed.connect(_on_pause_button_pressed)
		pause_button.button_down.connect(func():
			var tw = create_tween()
			tw.tween_property(pause_button, "scale", Vector2(0.88, 0.88), 0.08)
		)
		pause_button.button_up.connect(func():
			var tw = create_tween()
			tw.tween_property(pause_button, "scale", Vector2(1.0, 1.0), 0.08)
		)
	
	if gm:
		gm.coin_collected.connect(_on_coin_collected)
		gm.show_notification.connect(_show_toast)
		_on_coin_collected(gm.coins_collected, gm.total_level_coins)

func _on_pause_button_pressed() -> void:
	if pause_menu:
		pause_menu.open_pause()

func _on_coin_collected(current: int, total: int) -> void:
	if coin_label:
		coin_label.text = "%d / %d" % [current, total]
	
	if coin_box:
		var tw = create_tween()
		tw.tween_property(coin_box, "scale", Vector2(1.15, 1.15), 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(coin_box, "scale", Vector2(1.0, 1.0), 0.15).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _show_toast(message: String, duration: float = 2.0) -> void:
	if not toast_container or not toast_label:
		return
	
	toast_label.text = message
	
	if toast_tween and toast_tween.is_valid():
		toast_tween.kill()
	
	toast_container.pivot_offset = toast_container.size / 2.0
	toast_container.scale = Vector2(0.6, 0.6)
	toast_container.modulate.a = 0.0
	
	toast_tween = create_tween()
	toast_tween.set_parallel(true)
	toast_tween.tween_property(toast_container, "modulate:a", 1.0, 0.2)
	toast_tween.tween_property(toast_container, "scale", Vector2(1.05, 1.05), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	toast_tween.chain().tween_property(toast_container, "scale", Vector2(1.0, 1.0), 0.1)
	toast_tween.chain().tween_interval(duration)
	toast_tween.chain().set_parallel(true)
	toast_tween.tween_property(toast_container, "modulate:a", 0.0, 0.3)
	toast_tween.tween_property(toast_container, "scale", Vector2(0.8, 0.8), 0.3)
