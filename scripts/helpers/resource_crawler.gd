class_name ResourceCrawler
## Find and return custom resources in the project, wherever they may be.

## The root of the project directory.
const ENTRY_POINT: String = "res://"

## All filepaths of resource files, and their types - storing variable.
static var _resource_files: Dictionary[String, PackedStringArray] = {}

## All filepaths of resource files, and their types - getter variable.
static var resource_files: Dictionary[String, PackedStringArray]:
	get:
		if _resource_files.is_empty():
			_get_resource_files()
		return _resource_files


## Get all resources in the project that have the given [param type].
static func get_all(type: String) -> Array[Resource]:
	var resources: Array[Resource] = []
	if not resource_files.has(type):
		return resources

	var files: PackedStringArray = resource_files[type]
	for file: String in files:
		resources.append(ResourceLoader.load(file))

	return resources


## Get the valid resource files. 
static func _get_resource_files() -> void:
	_resource_files = _get_resource_files_in_dir(ENTRY_POINT)


## Get the valid resource files in a specific directory.
static func _get_resource_files_in_dir(dir: String) -> Dictionary[String, PackedStringArray]:
	var files: Dictionary[String, PackedStringArray] = {}
	for child: String in ResourceLoader.list_directory(dir):
		# Handle directories.
		if child.ends_with("/"):
			var dir_files: Dictionary[String, PackedStringArray] = _get_resource_files_in_dir(dir + child)
			for type: String in dir_files:
				var filelist: PackedStringArray = files.get_or_add(type, [])
				filelist.append_array(dir_files[type])

		# Handle files.
		else:
			var path: String = dir + child
			if _is_resource(path):
				var resource: Resource = ResourceLoader.load(path)
				var script: Script = resource.get_script()
				if script == null or script.get_global_name() == "":
					continue

				var filelist: PackedStringArray = files.get_or_add(script.get_global_name(), [])
				var _b: bool = filelist.append(path)

	return files


## Check if the file is a resource.
static func _is_resource(path: String) -> bool:
	return path.ends_with(".tres")
