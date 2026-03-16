extends Control

const ICON_HALF := Vector2(45.0, 45.0)


func _draw() -> void:
	for icon in get_children():
		if not icon is ResearchIcon:
			continue
		if not icon.visible or icon.parent_icon == null:
			continue
		var parent_purchased := PlayerWallet.is_purchased(icon.parent_icon.upgrade_item)
		var color := Color(0.3, 0.9, 0.3, 0.85) if parent_purchased else Color(0.3, 0.3, 0.3, 0.4)
		draw_line(
			icon.parent_icon.position + ICON_HALF,
			icon.position + ICON_HALF,
			color, 2.5
		)
