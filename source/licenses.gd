extends SceneTree
func _initialize():
	var folder="res://build/v%s/Windows/"%ProjectSettings.get_setting("application/config/version")
	var file=FileAccess.open(folder+"Godot-LICENSES.txt",FileAccess.WRITE)
	if file==null:
		push_error("Cannot write licenses in "+folder)
		quit(1)
		return
	file.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		file.store_line("\n"+component.name)
		for part in component.parts:
			for credit in part.copyright: file.store_line(credit)
			file.store_line(part.license)
	var licenses=Engine.get_license_info()
	for name in licenses:
		file.store_line("\n"+name+"\n"+licenses[name])
	file.close()
	quit()
