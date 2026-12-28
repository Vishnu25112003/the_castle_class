class_name SaveStore
## Writes a save so that a crash or a damaged file never loses the story.
## The save before the last one is always kept as a backup.


static func write(path: String, data: Dictionary) -> Error:
	var body := JSON.stringify(data)
	var fresh := path + ".new"
	var file := FileAccess.open(fresh, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(body.sha256_text() + "\n" + body)
	file.close()
	if _read_one(fresh).is_empty():
		return ERR_FILE_CANT_WRITE
	# A damaged save must never replace a good backup.
	if not _read_one(path).is_empty():
		var kept := DirAccess.rename_absolute(path, path + ".backup")
		if kept != OK:
			return kept
	return DirAccess.rename_absolute(fresh, path)


## Returns { "data": Dictionary, "from_backup": bool }. Empty data means no save.
static func read(path: String) -> Dictionary:
	var data := _read_one(path)
	if not data.is_empty():
		return {"data": data, "from_backup": false}
	data = _read_one(path + ".backup")
	return {"data": data, "from_backup": not data.is_empty()}


static func erase(path: String) -> void:
	for file: String in [path, path + ".backup", path + ".new"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)


static func _read_one(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var bytes := FileAccess.get_file_as_bytes(path)
	var cut := bytes.find(10)
	if cut != 64:
		return {}
	var body := bytes.slice(65).get_string_from_utf8()
	if body.to_utf8_buffer() != bytes.slice(65):
		return {}  # Something was added after the end.
	if body.sha256_text() != bytes.slice(0, 64).get_string_from_ascii():
		return {}
	var data: Variant = JSON.parse_string(body)
	return data if data is Dictionary else {}
