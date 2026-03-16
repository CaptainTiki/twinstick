extends Control

@onready var wallet_label: Label         = $Header/HBox/WalletLabel
@onready var _icon_layer:  Control       = $IconLayer
@onready var _hover_timer: Timer         = $HoverTimer
@onready var _tooltip:     PanelContainer = $Tooltip
@onready var _tip_name:    Label         = $Tooltip/Margin/VBox/NameLabel
@onready var _tip_desc:    Label         = $Tooltip/Margin/VBox/DescLabel
@onready var _tip_cost:    Label         = $Tooltip/Margin/VBox/CostLabel

## Maps icon node name → UpgradeRegistry key.
const UPGRADE_MAP: Dictionary = {
	"CoreIcon":               "core",
	"OverclockedBarrelIcon":  "overclocked_barrel",
	"ReinforcedFrameIcon":    "reinforced_frame",
	"HardenedTowerIcon":      "hardened_tower",
	"EfficientSynthesisIcon": "efficient_synthesis",
	"ExplosiveRoundsIcon":    "explosive_rounds",
	"CombatStimsIcon":        "combat_stims",
	"FortifiedWallsIcon":     "fortified_walls",
	"PowerConduitIcon":       "power_conduit",
	"DepletedCoresIcon":      "depleted_cores",
	"TacticalSprintIcon":     "tactical_sprint",
}

var _panning:         bool         = false
var _pan_start_mouse: Vector2
var _pan_start_pos:   Vector2
var _hovered_icon:    ResearchIcon = null


func _ready() -> void:
	UpgradeRegistry.build()
	for icon in _get_icons():
		var key: String = UPGRADE_MAP.get(icon.name, "")
		if key.is_empty():
			push_warning("ResearchMenu: icon '%s' has no entry in UPGRADE_MAP" % icon.name)
			continue
		icon.setup(UpgradeRegistry.find(key))
		icon.purchase_made.connect(_on_purchase_made)
		icon.mouse_entered.connect(_on_icon_hovered.bind(icon))
		icon.mouse_exited.connect(_on_icon_unhovered)
	# Core is always given for free
	if not PlayerWallet.is_purchased(UpgradeRegistry.core):
		PlayerWallet.purchase(UpgradeRegistry.core)
	_refresh_all()
	_refresh_wallet()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE:
		if event.pressed:
			_panning = true
			_pan_start_mouse = get_global_mouse_position()
			_pan_start_pos   = _icon_layer.position
			_hover_timer.stop()
			_tooltip.visible = false
		else:
			_panning = false
	elif event is InputEventMouseMotion and _panning:
		_icon_layer.position = _pan_start_pos + (get_global_mouse_position() - _pan_start_mouse)
		_icon_layer.queue_redraw()


func _get_icons() -> Array:
	var result := []
	for child in _icon_layer.get_children():
		if child is ResearchIcon:
			result.append(child)
	return result


func _on_purchase_made() -> void:
	SaveManager.save()
	_refresh_all()
	_refresh_wallet()
	_icon_layer.queue_redraw()


func _on_icon_hovered(icon: ResearchIcon) -> void:
	_hovered_icon = icon
	_hover_timer.start()


func _on_icon_unhovered() -> void:
	_hovered_icon = null
	_hover_timer.stop()
	_tooltip.visible = false


func _on_hover_timer_timeout() -> void:
	if _hovered_icon == null:
		return
	_show_tooltip(_hovered_icon)


func _show_tooltip(icon: ResearchIcon) -> void:
	var item := icon.upgrade_item
	_tip_name.text = item.display_name
	_tip_desc.text = item.description if not item.description.is_empty() else ""

	var parts: Array[String] = []
	if item.cost_bits   > 0: parts.append("%d Bits"   % item.cost_bits)
	if item.cost_cycles > 0: parts.append("%d Cycles" % item.cost_cycles)
	var cost_line := ("Cost: " + ", ".join(parts)) if not parts.is_empty() else "FREE"
	if item.max_purchases > 1:
		cost_line += "\n%d / %d purchased" % [PlayerWallet.purchase_count(item), item.max_purchases]
	_tip_cost.text = cost_line

	# Position near cursor, clamp so it stays on screen
	var mp    := get_global_mouse_position()
	var vp    := get_viewport_rect().size
	var tip_w := 220.0
	var tip_h := 120.0
	var x     := mp.x + 16.0
	if x + tip_w > vp.x:
		x = mp.x - tip_w - 16.0
	_tooltip.position = Vector2(x, clampf(mp.y + 16.0, 0.0, vp.y - tip_h))
	_tooltip.visible  = true


func _refresh_all() -> void:
	for icon in _get_icons():
		icon.refresh()


func _refresh_wallet() -> void:
	wallet_label.text = "BITS  %d     CYCLES  %d" % [PlayerWallet.total_bits, int(PlayerWallet.total_cycles)]


func _on_start_pressed() -> void:
	Main.load_level(Prefabs.debuglevelprefab)


func _on_stats_pressed() -> void:
	MenuManager.change_to_menu(Prefabs.stats_menu_prefab)


func _on_menu_pressed() -> void:
	MenuManager.change_to_menu(Prefabs.mainmenuprefab)
