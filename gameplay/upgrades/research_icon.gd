extends Control
class_name ResearchIcon

signal purchase_made

## Set in the scene editor — the icon this one requires to be purchased first.
@export var parent_icon: ResearchIcon = null

var upgrade_item: UpgradeItem = null

@onready var name_label: Label = $Margin/VBox/NameLabel
@onready var cost_label: Label = $Margin/VBox/CostLabel

var _bg_color: Color = Color(0.08, 0.08, 0.08)


func setup(item: UpgradeItem) -> void:
	upgrade_item = item
	refresh()


func refresh() -> void:
	if not upgrade_item:
		return

	name_label.text = upgrade_item.display_name

	var count     := PlayerWallet.purchase_count(upgrade_item)
	var maxed     := count >= upgrade_item.max_purchases
	var multi     := upgrade_item.max_purchases > 1

	# Build cost string
	var parts: Array[String] = []
	if upgrade_item.cost_bits   > 0: parts.append("%dB" % upgrade_item.cost_bits)
	if upgrade_item.cost_cycles > 0: parts.append("%dC" % upgrade_item.cost_cycles)
	var cost_str := " / ".join(parts) if not parts.is_empty() else "FREE"

	if multi:
		cost_label.text = "%d/%d  %s" % [count, upgrade_item.max_purchases, cost_str]
	else:
		cost_label.text = cost_str

	# Locked — parent not yet purchased
	if parent_icon != null and not PlayerWallet.is_purchased(parent_icon.upgrade_item):
		visible      = false
		mouse_filter = MOUSE_FILTER_IGNORE
		queue_redraw()
		return

	visible = true

	if maxed:
		_bg_color    = Color(0.1, 0.55, 0.1)
		mouse_filter = MOUSE_FILTER_STOP  # keep hover active for tooltip
	elif not PlayerWallet.can_afford(upgrade_item):
		_bg_color    = Color(0.45, 0.22, 0.05)
		mouse_filter = MOUSE_FILTER_STOP
	else:
		_bg_color    = Color(0.55, 0.52, 0.05)
		mouse_filter = MOUSE_FILTER_STOP

	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(center.x, center.y) - 2.0
	draw_circle(center, radius, _bg_color)
	draw_arc(center, radius, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.25), 1.5)


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if parent_icon != null and not PlayerWallet.is_purchased(parent_icon.upgrade_item):
		return
	if PlayerWallet.purchase_count(upgrade_item) >= upgrade_item.max_purchases:
		return
	if PlayerWallet.purchase(upgrade_item):
		purchase_made.emit()
