class_name Joiner
## Makes one shape of the small parts that never move on their own. A phone then
## draws a monster in a few pieces, and not in a hundred. The look stays the same.


## Parts that a script remembers in its variables may move or change, so they stay.
static func join(body: Node3D) -> void:
	var kept := {}
	var holders: Array[Node3D] = [body]
	for node in body.find_children("*", "Node3D", true, false):
		holders.append(node)
	for node in holders:
		if node.get_script():
			for part in node.get_property_list():
				if part["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
					_keep(node.get(part["name"]), kept)
	for node in holders.filter(func(each): return each.get_child_count() > 1):
		_join_children(node, kept)


static func _keep(value: Variant, kept: Dictionary) -> void:
	if value is Node:
		kept[value] = true
	elif value is Array:
		for each in value:
			_keep(each, kept)
	elif value is Dictionary:
		_keep(value.values(), kept)


static func _join_children(parent: Node3D, kept: Dictionary) -> void:
	var groups := {}
	for child in parent.get_children():
		if child is not MeshInstance3D or child.get_script() or child.get_child_count() > 0 or not child.visible or kept.has(child) \
				or (child.name != &"" and not child.name.begins_with("@")) or child.mesh == null or child.mesh.get_surface_count() != 1:
			continue
		var look := child.material_override as StandardMaterial3D
		if look == null or look.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		var key := [look.albedo_color, look.emission_energy_multiplier if look.emission_enabled else 0.0, look.emission, look.albedo_texture,
				look.uv1_scale, look.uv1_triplanar, look.roughness, look.metallic, look.shading_mode, look.cull_mode, child.layers, child.cast_shadow]
		groups.get_or_add(key, []).append(child)
	for group: Array in groups.values():
		if group.size() < 2:
			continue
		var points := PackedVector3Array()
		var normals := PackedVector3Array()
		var faces := PackedInt32Array()
		for part: MeshInstance3D in group:
			var arrays := part.mesh.surface_get_arrays(0)
			var place := part.transform
			var turn := Transform3D(place.basis.inverse().transposed(), Vector3.ZERO)
			var start := points.size()
			points.append_array(place * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
			for normal in turn * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array):
				normals.append(normal.normalized())
			var own: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			for i in own.size():
				own[i] += start
			faces.append_array(own)
		var all := []
		all.resize(Mesh.ARRAY_MAX)
		all[Mesh.ARRAY_VERTEX] = points
		all[Mesh.ARRAY_NORMAL] = normals
		all[Mesh.ARRAY_INDEX] = faces
		var shape := ArrayMesh.new()
		shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
		var first: MeshInstance3D = group[0]
		var joined := MeshInstance3D.new()
		joined.mesh = shape
		joined.material_override = first.material_override
		joined.layers = first.layers
		joined.cast_shadow = first.cast_shadow
		parent.add_child(joined)
		for part: MeshInstance3D in group:
			parent.remove_child(part)
			part.free()
