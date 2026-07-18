package core.ipod;

/**
	The core storage port (design D2): a string key/value store. The web shell
	implements it over `localStorage`; core tests use `MemoryStorage`. Kept
	deliberately tiny so every target can satisfy it.
**/
interface Storage {
	function getItem(key:String):Null<String>;
	function setItem(key:String, value:String):Void;
	function removeItem(key:String):Void;
}

/** In-memory `Storage` — the test fake and a safe default when no platform
	store exists. Pure, so it runs on every target. **/
class MemoryStorage implements Storage {
	final map = new Map<String, String>();

	public function new() {}

	public function getItem(key:String):Null<String> {
		return map.exists(key) ? map.get(key) : null;
	}

	public function setItem(key:String, value:String):Void {
		map.set(key, value);
	}

	public function removeItem(key:String):Void {
		map.remove(key);
	}
}
