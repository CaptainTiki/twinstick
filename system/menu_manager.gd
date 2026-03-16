extends Node
class_name MenuManager

static var instance: MenuManager

@onready var menu_root: Control = $MenuRoot

var current_menu: Control = null
var current_modal: Control = null

static func change_to_menu(menu: PackedScene) -> void:
	if instance.current_menu:
		instance.current_menu.queue_free()
	instance.current_menu = menu.instantiate()
	instance.menu_root.add_child(instance.current_menu)

static func show_modal(menu: PackedScene) -> void:
	if instance.current_modal:
		instance.current_modal.queue_free()
	instance.current_modal = menu.instantiate()
	instance.menu_root.add_child(instance.current_modal)

static func close_modal() -> void:
	if instance.current_modal:
		instance.current_modal.queue_free()
		instance.current_modal = null

func _ready() -> void:
	instance = self


func show_menus() -> void:
	if current_menu:
		current_menu.show()


func hide_menus() -> void:
	if current_menu:
		current_menu.hide()
