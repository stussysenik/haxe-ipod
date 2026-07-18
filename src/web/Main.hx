package web;

import js.Browser;

/**
	Web shell entry point. Mounts the iPod app into `#app` once the DOM is ready.
**/
class Main {
	static function main() {
		final mount = Browser.document.getElementById("app");
		if (mount == null) {
			return;
		}
		new App(mount);
	}
}
