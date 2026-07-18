package web;

import core.ipod.Storage;

/**
	The web implementation of the core `Storage` port, over `localStorage`.
	Every call is guarded: private-mode / quota / disabled-storage throw, and a
	persistence failure must never break the app, so failures degrade to a no-op
	(reads return null). The in-memory fallback keeps a live session working.
**/
class BrowserStorage implements Storage {
	final fallback = new core.ipod.MemoryStorage();
	final available:Bool;

	public function new() {
		available = probe();
	}

	static function probe():Bool {
		return try {
			final ls = js.Browser.window.localStorage;
			ls.setItem("__ipod_probe__", "1");
			ls.removeItem("__ipod_probe__");
			true;
		} catch (_) {
			false;
		}
	}

	public function getItem(key:String):Null<String> {
		if (!available) {
			return fallback.getItem(key);
		}
		return try js.Browser.window.localStorage.getItem(key) catch (_) null;
	}

	public function setItem(key:String, value:String):Void {
		if (!available) {
			fallback.setItem(key, value);
			return;
		}
		try
			js.Browser.window.localStorage.setItem(key, value)
		catch (_) {}
	}

	public function removeItem(key:String):Void {
		if (!available) {
			fallback.removeItem(key);
			return;
		}
		try
			js.Browser.window.localStorage.removeItem(key)
		catch (_) {}
	}
}
