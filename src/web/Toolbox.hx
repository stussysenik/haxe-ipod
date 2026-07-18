package web;

import js.html.Element;
import js.html.InputElement;
import core.ipod.Model;
import core.ipod.Color;
import core.ipod.Intent;

/**
	The colour toolbox (spec: theming). Four zones (case / background / wheel
	ring / centre), the 138-tone OKLCH grey system, the Apple finishes, a
	validated hex input, and each zone's persisted "Recent Custom" history — all
	driven from core (`Color`) and dispatched as `Intent`s through the reducer.
**/
class Toolbox {
	public final root:Element;

	final dispatch:Intent->Void;
	final getModel:Void->WorkbenchModel;

	final familyRow:Element;
	final swatchGrid:Element;
	final finishRow:Element;
	final recentRow:Element;
	final hexInput:InputElement;
	final hexError:Element;
	final tabs:Array<Element> = [];

	var target:ColorTarget = Case;
	var familyId:String = "neutral";

	public function new(dispatch:Intent->Void, getModel:Void->WorkbenchModel) {
		this.dispatch = dispatch;
		this.getModel = getModel;

		root = Dom.el("div", "toolbox");
		root.setAttribute("hidden", "true");
		root.setAttribute("aria-label", "Colour toolbox");

		final header = Dom.el("div", "toolbox-header");
		header.appendChild(Dom.el("span", "toolbox-title", "Colours"));
		final close = Dom.el("button", "toolbox-close", "✕");
		close.addEventListener("click", _ -> hide());
		header.appendChild(close);
		root.appendChild(header);

		// Zone tabs.
		final tabRow = Dom.el("div", "toolbox-tabs");
		for (t in [
			{t: Case, l: "Case"},
			{t: Bg, l: "Background"},
			{t: Ring, l: "Ring"},
			{t: Center, l: "Center"}
		]) {
			final tab = Dom.el("button", "toolbox-tab", t.l);
			final tt = t.t;
			tab.addEventListener("click", _ -> {
				target = tt;
				refresh();
			});
			tabs.push(tab);
			tabRow.appendChild(tab);
		}
		root.appendChild(tabRow);

		// Grey families.
		familyRow = Dom.el("div", "toolbox-families");
		for (fam in Color.GREY_FAMILIES) {
			final b = Dom.el("button", "toolbox-family", fam.label);
			final id = fam.id;
			b.addEventListener("click", _ -> {
				familyId = id;
				refresh();
			});
			familyRow.appendChild(b);
		}
		root.appendChild(familyRow);

		swatchGrid = Dom.el("div", "toolbox-swatches");
		root.appendChild(swatchGrid);

		root.appendChild(Dom.el("div", "toolbox-label", "Apple finishes"));
		finishRow = Dom.el("div", "toolbox-finishes");
		root.appendChild(finishRow);

		root.appendChild(Dom.el("div", "toolbox-label", "Recent"));
		recentRow = Dom.el("div", "toolbox-recent");
		root.appendChild(recentRow);

		// Hex input.
		final hexWrap = Dom.el("div", "toolbox-hex");
		hexInput = cast Dom.el("input");
		hexInput.className = "toolbox-hex-input";
		hexInput.placeholder = "#rrggbb";
		hexInput.setAttribute("aria-label", "Hex colour");
		final apply = Dom.el("button", "toolbox-hex-apply", "Apply");
		apply.addEventListener("click", _ -> applyHex());
		hexInput.addEventListener("keydown", (e:js.html.KeyboardEvent) -> if (e.key == "Enter") applyHex());
		hexWrap.appendChild(hexInput);
		hexWrap.appendChild(apply);
		root.appendChild(hexWrap);
		hexError = Dom.el("div", "toolbox-hex-error");
		root.appendChild(hexError);

		buildFinishes();
		refresh();
	}

	public function show():Void {
		root.removeAttribute("hidden");
		refresh();
	}

	public function hide():Void {
		root.setAttribute("hidden", "true");
	}

	public function toggle():Void {
		if (root.hasAttribute("hidden")) {
			show();
		} else {
			hide();
		}
	}

	function intentFor(hex:String):Intent {
		return switch (target) {
			case Case: SetSkinColor(hex);
			case Bg: SetBgColor(hex);
			case Ring: SetRingColor(hex);
			case Center: SetCenterColor(hex);
		}
	}

	function choose(hex:String):Void {
		dispatch(intentFor(hex));
		dispatch(SaveCustomColor(target, hex));
		refresh();
	}

	function applyHex():Void {
		final v = StringTools.trim(hexInput.value);
		if (!Color.validateHex(v)) {
			hexError.textContent = "Enter #rgb or #rrggbb";
			return;
		}
		hexError.textContent = "";
		choose(v);
	}

	function buildFinishes():Void {
		for (f in Color.APPLE_FINISHES) {
			final sw = Dom.el("button", "toolbox-finish");
			sw.style.background = f.hex;
			sw.title = f.label + " · " + f.generation;
			sw.setAttribute("aria-label", f.label);
			final hex = f.hex;
			sw.addEventListener("click", _ -> choose(hex));
			finishRow.appendChild(sw);
		}
	}

	function refresh():Void {
		for (i in 0...tabs.length) {
			final active = switch (target) {
				case Case: i == 0;
				case Bg: i == 1;
				case Ring: i == 2;
				case Center: i == 3;
			};
			tabs[i].className = active ? "toolbox-tab active" : "toolbox-tab";
		}

		Dom.clear(swatchGrid);
		final family = Color.GREY_FAMILIES.filter(f -> f.id == familyId)[0];
		for (swatch in Color.buildGreyRamp(family)) {
			final sw = Dom.el("button", "toolbox-swatch");
			sw.style.background = swatch.hex;
			sw.setAttribute("aria-label", swatch.label);
			final hex = swatch.hex;
			sw.addEventListener("click", _ -> choose(hex));
			swatchGrid.appendChild(sw);
		}

		Dom.clear(recentRow);
		final history = getModel().savedColors;
		final list = switch (target) {
			case Case: history.case_;
			case Bg: history.bg;
			case Ring: history.ring;
			case Center: history.center;
		};
		for (hex in list) {
			final sw = Dom.el("button", "toolbox-recent-swatch");
			sw.style.background = hex;
			sw.setAttribute("aria-label", hex);
			final h = hex;
			sw.addEventListener("click", _ -> choose(h));
			recentRow.appendChild(sw);
		}
	}
}
