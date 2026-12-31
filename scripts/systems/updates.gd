class_name Updates
extends HTTPRequest
## Tells the title screen when GitHub has a newer test app than this one, like in Notespace.
## Only for the APK that publish_apk.sh makes: a shop updates by itself. How to remove it: Plan/RELEASE.md.

signal found(version: int)

const PLACE := "https://github.com/Vishnu25112003/the_castle_class/releases/"
const FILE := "version.json"
const APK := "the_castle_school.apk"

static var place := PLACE


## The number of this app, or 0 when it does not look for updates.
static func mine() -> int:
	return number(FileAccess.get_file_as_string("res://" + FILE)) if OS.has_feature("github_updates") else 0


static func number(text: String) -> int:
	var json := JSON.new()
	var data: Variant = json.data if json.parse(text) == OK else null  # parse_string would print an error.
	return int(data["versionCode"]) if data is Dictionary and data.get("versionCode") is float else 0


## The browser of the phone downloads the app, and Android asks to install it.
static func open(version: int) -> void:
	OS.shell_open(apk(version))


## The link of exactly this version. For a minute after a new release, "latest" can still give the old file.
static func apk(version: int) -> String:
	return place + "download/v%d/" % version + APK


## Without internet nothing happens, and the game goes on.
func look(than: int) -> void:
	timeout = 15.0
	body_size_limit = 10000
	request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		var newest := number(body.get_string_from_utf8()) if result == RESULT_SUCCESS and code == 200 else 0
		if newest > than:
			found.emit(newest))
	request(place + "latest/download/" + FILE)
