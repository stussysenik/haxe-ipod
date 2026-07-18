package web;

import js.html.Element;
import js.Browser;

/** Terse retained-DOM helpers — no framework (design D1). **/
class Dom {
	public static function el(tag:String, ?cls:String, ?text:String):Element {
		final e = Browser.document.createElement(tag);
		if (cls != null) {
			e.className = cls;
		}
		if (text != null) {
			e.textContent = text;
		}
		return e;
	}

	/** Inline SVG from markup (wheel glyphs, battery). **/
	public static function svg(markup:String):Element {
		final wrap = Browser.document.createElement("div");
		wrap.innerHTML = markup;
		return cast wrap.firstElementChild;
	}

	public static inline function clear(e:Element):Void {
		e.textContent = "";
	}
}
