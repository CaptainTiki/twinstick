extends PanelContainer
class_name UpgradeNodeUI

signal purchase_made

var item: UpgradeItem = null

@onready var name_label:   Label = $Margin/VBox/NameLabel
@onready var cost_label:   Label = $Margin/VBox/CostLabel
@onready var status_label: Label = $Margin/VBox/StatusLabel


func setup(upgrade: UpgradeItem) -> void:
	item = upgrade
	refresh()


func refresh() -> void:
	name_label.text = item.display_name

	var cost_parts: Array[String] = []
	if item.cost_bits   > 0: cost_parts.append("%d BITS"   % item.cost_bits)
	if item.cost_cycles > 0: cost_parts.append("%d CYCLES" % item.cost_cycles)
	cost_label.text = "  ".join(cost_parts) if not cost_parts.is_empty() else "FREE"

	if PlayerWallet.is_purchased(item):
		status_label.text = "PURCHASED"
		modulate = Color(0.4, 1.0, 0.4)
		mouse_filter = MOUSE_FILTER_IGNORE
	elif not PlayerWallet.prerequisites_met(item):
		status_label.text = "LOCKED"
		modulate = Color(0.4, 0.4, 0.4)
		mouse_filter = MOUSE_FILTER_IGNORE
	elif not PlayerWallet.can_afford(item):
		status_label.text = "NEED MORE"
		modulate = Color(0.8, 0.5, 0.3)
		mouse_filter = MOUSE_FILTER_STOP
	else:
		status_label.text = "AVAILABLE"
		modulate = Color(1.0, 1.0, 0.3)
		mouse_filter = MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if PlayerWallet.purchase(item):
			purchase_made.emit()
