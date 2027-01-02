extends RefCounted
## Browser-local checkpoint storage. Keep a session copy across scene changes
## even when browser policies reject persistent storage. No network or login.
const KEY := "galatama.tutorial.progress.v1"
static var session_text := ""
static var temporary := false
static var preserve_existing := false

func read_text() -> String:
	if not session_text.is_empty():
		return session_text
	var result: Variant = browser_read()
	if result is String:
		return result
	temporary = true
	return ""

func preserve_unreadable() -> void:
	# Never overwrite a corrupt or newer saved profile.
	preserve_existing = true
	temporary = true

func write_text(value: String) -> void:
	session_text = value
	if preserve_existing:
		return
	var stored: Variant = browser_write(value)
	temporary = stored != true

func is_temporary() -> bool:
	return temporary


func browser_read() -> Variant:
	return JavaScriptBridge.eval("(function(){try{return localStorage.getItem(" + JSON.stringify(KEY) + ") || ''; }catch(e){return null;}})()")

func browser_write(value: String) -> Variant:
	return JavaScriptBridge.eval("(function(){try{localStorage.setItem(" + JSON.stringify(KEY) + "," + JSON.stringify(value) + ");return true;}catch(e){return false;}})()")
