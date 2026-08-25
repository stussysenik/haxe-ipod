package web;

import js.html.Element;
import js.html.InputElement;
import core.ipod.Model;
import core.ipod.Geometry;
import core.ipod.Color;
import core.ipod.Format;
import core.ipod.Os;
import core.ipod.AsciiView;
import core.ipod.Marquee;
import core.ipod.Intent;

/**
	Retained-DOM renderer (design D1/D3). Builds the device once, then
	`update(model)` mutates text / classes / CSS variables in place — no rebuild,
	so playback ticks never reset the marquee. All display data derives purely
	from core (`Geometry`, `Color`, `Format`, `Os`). A `rAF` marquee pass
	(`animate`) only writes transforms.
**/
class Renderer {
	public final root:Element;
	public final device:Element;
	public final wheel:Element;
	public final centerButton:Element;

	final stage:Element;
	// status bar
	final statusTitle:Element;
	final batteryFill:Element;
	// menu
	final menuScreen:Element;
	final menuList:Element;
	final menuPreview:Element;
	final menuRows:Array<Element> = [];
	// now playing
	final npScreen:Element;
	final npArtwork:InputElement;
	final npArtworkImg:js.html.ImageElement;
	final npTitle:Element;
	final npArtist:Element;
	final npAlbum:Element;
	final npRating:Element;
	final ratingStars:Array<Element> = [];
	final npTrack:Element;
	final npTrackNum:Element;
	final npTotalTracks:Element;
	final npElapsed:Element;
	final npRemaining:Element;
	final npFill:Element;
	final asciiPane:Element;

	// Latest model, so editable-field commits can read sibling values.
	var current:WorkbenchModel;

	// edit-mode inline inputs
	final editTitle:InputElement;
	final editArtist:InputElement;
	final editAlbum:InputElement;

	// marquee lines, cached so animation never re-queries the DOM
	final marquees:Array<Element> = [];

	public var onIntent:core.ipod.Intent->Void = _ -> {};
	public var onArtwork:String->Void = _ -> {};

	var marqueeStartMs:Float = 0;

	public function new(mount:Element) {
		root = mount;
		stage = Dom.el("div", "stage");
		device = Dom.el("div", "device");
		device.setAttribute("role", "application");
		device.setAttribute("aria-label", "iPod Classic");

		final screen = Dom.el("div", "screen");
		final glass = Dom.el("div", "glass");
		final statusBar = Dom.el("div", "status-bar");
		statusTitle = Dom.el("span", "status-title", "RE:MIX");
		final battery = buildBattery();
		batteryFill = battery.querySelector(".battery-fill");
		statusBar.appendChild(statusTitle);
		statusBar.appendChild(battery);

		final body = Dom.el("div", "screen-body");

		// ── menu screen ──
		menuScreen = Dom.el("div", "menu-screen");
		menuList = Dom.el("ul", "menu-list");
		menuList.setAttribute("role", "menu");
		for (i in 0...Os.MENU_ITEMS.length) {
			final row = Dom.el("li", "menu-row");
			row.setAttribute("role", "menuitem");
			final label = Dom.el("span", "menu-label", Os.MENU_ITEMS[i].label);
			final chevron = Dom.el("span", "menu-chevron", "›");
			row.appendChild(label);
			row.appendChild(chevron);
			final idx = i;
			row.addEventListener("click", _ -> onIntent(core.ipod.Intent.SetOsMenuIndex(idx)));
			menuRows.push(row);
			menuList.appendChild(row);
		}
		menuPreview = Dom.el("div", "menu-preview");
		menuScreen.appendChild(menuList);
		menuScreen.appendChild(menuPreview);

		// ── now playing screen ──
		npScreen = Dom.el("div", "nowplaying-screen");
		final artworkWrap = Dom.el("div", "np-artwork");
		npArtworkImg = cast Dom.el("img");
		npArtworkImg.className = "np-artwork-img";
		npArtwork = cast Dom.el("input");
		npArtwork.type = "file";
		npArtwork.accept = "image/*";
		npArtwork.className = "np-artwork-input";
		npArtwork.addEventListener("change", _ -> readArtwork());
		artworkWrap.appendChild(npArtworkImg);
		artworkWrap.appendChild(npArtwork);

		final meta = Dom.el("div", "np-meta");
		npTitle = Dom.el("div", "np-title");
		npArtist = Dom.el("div", "np-artist");
		npAlbum = Dom.el("div", "np-album");
		editTitle = mkEdit(v -> onIntent(core.ipod.Intent.UpdateTitle(v)));
		editArtist = mkEdit(v -> onIntent(core.ipod.Intent.UpdateArtist(v)));
		editAlbum = mkEdit(v -> onIntent(core.ipod.Intent.UpdateAlbum(v)));
		final titleWrap = marqueeWrap(npTitle);
		final artistWrap = marqueeWrap(npArtist);
		final albumWrap = marqueeWrap(npAlbum);
		meta.appendChild(titleWrap);
		meta.appendChild(editTitle);
		meta.appendChild(artistWrap);
		meta.appendChild(editArtist);
		meta.appendChild(albumWrap);
		meta.appendChild(editAlbum);

		// Rating: five stars, each selectable in edit mode (1–5).
		npRating = Dom.el("div", "np-rating");
		for (i in 0...5) {
			final star = Dom.el("span", "np-star", "☆");
			final value = i + 1;
			star.addEventListener("click", _ -> {
				if (current != null && current.interaction.isNowPlayingEditable) {
					onIntent(Intent.UpdateRating(value));
				}
			});
			ratingStars.push(star);
			npRating.appendChild(star);
		}

		// "N of M" with both numbers editable in edit mode.
		npTrack = Dom.el("div", "np-track");
		npTrackNum = Dom.el("span", "np-tracknum");
		npTotalTracks = Dom.el("span", "np-totaltracks");
		editableInt(npTrackNum, v -> onIntent(Intent.UpdateTrackNumber(v)));
		editableInt(npTotalTracks, v -> onIntent(Intent.UpdateTotalTracks(v)));
		npTrack.appendChild(npTrackNum);
		npTrack.appendChild(Dom.el("span", "np-track-of", " of "));
		npTrack.appendChild(npTotalTracks);

		// Rating + track sit inside the right meta column (reference layout).
		meta.appendChild(npRating);
		meta.appendChild(npTrack);

		// 2-column content grid: artwork | meta (reference IpodNowPlayingScene).
		final content = Dom.el("div", "np-content");
		content.appendChild(artworkWrap);
		content.appendChild(meta);

		// Playback footer spans the bottom, below the grid.
		final progress = Dom.el("div", "np-progress");
		npElapsed = Dom.el("span", "np-elapsed");
		final barTrack = Dom.el("div", "np-bar");
		npFill = Dom.el("div", "np-fill");
		barTrack.appendChild(npFill);
		npRemaining = Dom.el("span", "np-remaining");
		// Elapsed edits currentTime; remaining edits duration (= current + remaining).
		editableTime(npElapsed, secs -> onIntent(Intent.UpdateCurrentTime(secs)));
		editableTime(npRemaining, secs -> {
			if (current != null) {
				onIntent(Intent.UpdateDuration(current.metadata.currentTime + secs));
			}
		});
		progress.appendChild(npElapsed);
		progress.appendChild(barTrack);
		progress.appendChild(npRemaining);

		npScreen.appendChild(content);
		npScreen.appendChild(progress);

		body.appendChild(menuScreen);
		body.appendChild(npScreen);

		screen.appendChild(glass);
		screen.appendChild(statusBar);
		screen.appendChild(body);

		// ── ascii overlay ──
		asciiPane = Dom.el("pre", "ascii-pane");

		// ── wheel ──
		wheel = Dom.el("div", "wheel");
		wheel.setAttribute("role", "group");
		wheel.setAttribute("aria-label", "Click wheel");
		wheel.appendChild(wheelLabel("wheel-menu", "MENU"));
		wheel.appendChild(wheelGlyph("wheel-prev", PREV_SVG, "Previous"));
		wheel.appendChild(wheelGlyph("wheel-next", NEXT_SVG, "Next"));
		wheel.appendChild(wheelGlyph("wheel-play", PLAY_SVG, "Play or pause"));
		centerButton = Dom.el("button", "center-button");
		centerButton.setAttribute("aria-label", "Select");
		centerButton.setAttribute("data-testid", "click-wheel-center");
		wheel.appendChild(centerButton);

		device.appendChild(screen);
		device.appendChild(asciiPane);
		device.appendChild(wheel);
		stage.appendChild(device);
		root.appendChild(stage);
	}

	// ── build helpers ────────────────────────────────────────────────

	function mkEdit(commit:String->Void):InputElement {
		final input:InputElement = cast Dom.el("input");
		input.className = "np-edit";
		input.name = "np-edit";
		input.addEventListener("input", _ -> commit(input.value));
		return input;
	}

	function marqueeWrap(inner:Element):Element {
		final wrap = Dom.el("div", "marquee");
		wrap.appendChild(inner);
		marquees.push(wrap);
		return wrap;
	}

	/** Make a span commit its text on blur / Enter (used for editable fields). **/
	function onCommit(el:Element, commit:String->Void):Void {
		el.addEventListener("blur", _ -> commit(el.textContent));
		el.addEventListener("keydown", (e:js.html.KeyboardEvent) -> {
			if (e.key == "Enter") {
				e.preventDefault();
				(cast el : js.html.Element).blur();
			}
		});
	}

	function editableTime(el:Element, commit:Int->Void):Void {
		onCommit(el, text -> {
			final secs = Format.parseTimecode(text);
			if (secs != null) {
				commit(secs);
			}
			// After dispatch + renderer.update, isFocused might still be true
			// during event dispatch, blocking textContent update. Force it.
			el.textContent = text;
		});
	}

	function editableInt(el:Element, commit:Int->Void):Void {
		onCommit(el, text -> {
			final n = Std.parseInt(StringTools.trim(text));
			if (n != null) {
				commit(n);
			}
			el.textContent = text;
		});
	}

	function wheelLabel(cls:String, text:String):Element {
		final e = Dom.el("button", "wheel-label " + cls, text);
		e.setAttribute("aria-label", text);
		return e;
	}

	function wheelGlyph(cls:String, svg:String, label:String):Element {
		final e = Dom.el("button", "wheel-label " + cls);
		e.innerHTML = svg;
		e.setAttribute("aria-label", label);
		return e;
	}

	function buildBattery():Element {
		final wrap = Dom.el("span", "status-battery");
		wrap.innerHTML = '<svg width="19" height="9" viewBox="0 0 19 9" aria-label="Battery">'
			+ '<rect x="0.5" y="0.5" width="16" height="8" rx="1.5" fill="#F7F7F5" stroke="#747474"/>'
			+ '<rect class="battery-fill" x="1.5" y="1.5" width="14" height="6" rx="0.8" fill="#49B15E"/>'
			+ '<rect x="17" y="2.5" width="2" height="4" rx="1" fill="#747474"/></svg>';
		return wrap;
	}

	// ── artwork upload ───────────────────────────────────────────────

	function readArtwork():Void {
		final files = npArtwork.files;
		if (files == null || files.length == 0) {
			return;
		}
		final reader = new js.html.FileReader();
		reader.onload = _ -> onArtwork(cast reader.result);
		reader.readAsDataURL(files.item(0));
	}

	// ── update (targeted, in place) ──────────────────────────────────

	public function update(m:WorkbenchModel):Void {
		current = m;
		final p = m.presentation;
		// Resolve wheel colours (empty ring/center → derive from case).
		final wheelC = Color.deriveWheelColors(p.skinColor);
		final ring = p.ringColor != "" ? p.ringColor : wheelC.gradientVia;
		final center = p.centerColor != "" ? p.centerColor : wheelC.centerVia;
		final gasket = Color.deriveGasketColor(p.skinColor);

		// Colour zones as CSS variables (one source of truth, live preview).
		setVar("--skin", p.skinColor);
		setVar("--bg", p.bgColor);
		setVar("--ring", ring);
		setVar("--center", center);
		setVar("--back", p.backColor);
		setVar("--edge", p.edgeColor);
		setVar("--bezel", p.bezelColor);
		setVar("--gasket", gasket);
		setVar("--wheel-label", wheelC.labelColor);

		// Geometry from the active preset.
		final g = Geometry.machined(core.ipod.Presets.get(p.hardwarePreset).shellHeightPx);
		setVar("--shell-w", g.shell.width + "px");
		setVar("--shell-h", g.shell.height + "px");
		setVar("--shell-radius", g.shell.radius + "px");
		setVar("--screen-w", g.screen.frameWidth + "px");
		setVar("--screen-h", g.screen.frameHeight + "px");
		setVar("--screen-radius", g.screen.outerRadius + "px");
		setVar("--wheel-size", g.wheel.size + "px");
		setVar("--center-size", g.wheel.centerSize + "px");
		setVar("--seat", Geometry.wheelLabelSeatPx(g.wheel) + "px");
		device.style.setProperty("--tracking", core.ipod.Presets.get(p.hardwarePreset).labelTracking);

		// Screen + wheel content tokens (hand-tuned per preset; 1:1 with reference).
		final preset = core.ipod.Presets.get(p.hardwarePreset);
		final sc = preset.screen;
		setVar("--status-h", sc.statusBarHeight + "px");
		setVar("--content-px", sc.contentPaddingX + "px");
		setVar("--content-pt", sc.contentPaddingTop + "px");
		setVar("--content-gap", sc.contentGapX + "px");
		setVar("--artwork-size", sc.artworkSize + "px");
		setVar("--artwork-col", sc.artworkColumnWidth + "px");
		setVar("--progress-h", sc.progressHeight + "px");
		setVar("--progress-bottom", sc.progressBottom + "px");
		setVar("--progress-px", sc.progressPaddingX + "px");
		setVar("--title-fs", sc.titleFontSize + "px");
		setVar("--artist-fs", sc.artistFontSize + "px");
		setVar("--album-fs", sc.albumFontSize + "px");
		setVar("--meta-fs", sc.metaFontSize + "px");
		setVar("--title-mb", sc.titleMarginBottom + "px");
		setVar("--artist-mb", sc.artistMarginBottom + "px");
		setVar("--album-mb", sc.albumMarginBottom + "px");
		setVar("--meta-mb", sc.metaMarginBottom + "px");
		setVar("--wheel-label-fs", preset.wheel.labelFontSize + "px");

		// Fit-to-viewport, WIDTH-derived so portrait URL-bar height changes
		// (which alter innerHeight, not innerWidth) never rescale the device.
		final vw = js.Browser.window.innerWidth;
		setVar("--fit", Std.string(Math.min(1, (vw - 40) / g.shell.width)));

		// View mode class on the stage.
		stage.className = "stage mode-" + (p.viewMode : String);

		// Screen selection + slide direction.
		final onMenu = m.interaction.osScreen == Menu;
		device.setAttribute("data-screen", onMenu ? "menu" : "now-playing");
		statusTitle.textContent = onMenu ? "RE:MIX" : "Now Playing";

		// Battery fill width (14 px track).
		final lvl = m.interaction.batteryLevel;
		(cast batteryFill : Element).setAttribute("width", Std.string(Math.max(0, Math.min(14, 14 * lvl))));

		updateMenu(m);
		updateNowPlaying(m);
		updateAscii(m);
		measureMarquees();
	}

	function updateMenu(m:WorkbenchModel):Void {
		final idx = m.interaction.menuIndex;
		for (i in 0...menuRows.length) {
			final selected = i == idx;
			menuRows[i].className = selected ? "menu-row selected" : "menu-row";
			if (selected) {
				menuRows[i].setAttribute("aria-current", "true");
			} else {
				menuRows[i].removeAttribute("aria-current");
			}
		}
		menuPreview.textContent = Os.MENU_ITEMS[idx].label;
	}

	function updateNowPlaying(m:WorkbenchModel):Void {
		final meta = m.metadata;
		final editable = m.interaction.isNowPlayingEditable;
		device.setAttribute("data-editing", editable ? "true" : "false");

		setText(npTitle, meta.title);
		setText(npArtist, meta.artist);
		setText(npAlbum, meta.album);
		syncEdit(editTitle, meta.title);
		syncEdit(editArtist, meta.artist);
		syncEdit(editAlbum, meta.album);

		if (npArtworkImg.getAttribute("src") != meta.artwork) {
			npArtworkImg.setAttribute("src", meta.artwork);
		}

		// Rating stars (1–5), filled up to the rating.
		for (i in 0...ratingStars.length) {
			ratingStars[i].textContent = i < meta.rating ? "★" : "☆";
		}
		npRating.setAttribute("data-editable", editable ? "true" : "false");

		// Editable "N of M".
		setText(npTrackNum, Std.string(meta.trackNumber));
		setText(npTotalTracks, Std.string(meta.totalTracks));
		setEditable(npTrackNum, editable);
		setEditable(npTotalTracks, editable);

		// Timecodes (editable in edit mode; skip while focused so typing isn't clobbered).
		setEditable(npElapsed, editable);
		setEditable(npRemaining, editable);
		if (!isFocused(npElapsed)) {
			npElapsed.textContent = Format.timecode(meta.currentTime);
		}
		if (!isFocused(npRemaining)) {
			npRemaining.textContent = Format.remaining(meta.currentTime, meta.duration);
		}
		final pct = meta.duration > 0 ? meta.currentTime / meta.duration : 0;
		npFill.style.width = (Math.max(0, Math.min(1, pct)) * 100) + "%";
	}

	inline function setEditable(el:Element, on:Bool):Void {
		(cast el : js.html.Element).contentEditable = on ? "true" : "false";
	}

	inline function isFocused(el:Element):Bool {
		return js.Browser.document.activeElement == el;
	}

	function updateAscii(m:WorkbenchModel):Void {
		if ((m.presentation.viewMode : String) != "ascii") {
			return;
		}
		asciiPane.textContent = AsciiView.render(m);
	}

	// Marquee metrics measured on update() (a reflow), reused every frame so the
	// rAF pass writes only transforms — no per-frame layout thrash.
	final marqueeMetrics:Array<MarqueeMetrics> = [];
	var anyOverflow = false;

	/** Measure overflow once per model change (safe reflow point). **/
	function measureMarquees():Void {
		anyOverflow = false;
		while (marqueeMetrics.length < marquees.length) {
			marqueeMetrics.push({containerWidth: 0, contentWidth: 0});
		}
		for (i in 0...marquees.length) {
			final wrap = marquees[i];
			final inner:Element = cast wrap.firstElementChild;
			final metrics = marqueeMetrics[i];
			metrics.containerWidth = wrap.clientWidth;
			metrics.contentWidth = inner.scrollWidth;
			final over = Marquee.hasOverflow(metrics);
			if (over) {
				wrap.classList.add("overflow");
				anyOverflow = true;
			} else {
				wrap.classList.remove("overflow");
				inner.style.transform = "";
			}
		}
	}

	/** rAF pass: writes only transforms (offset is pure core math), and only
		when something overflows — otherwise the frame is a no-op. **/
	public function animate(m:WorkbenchModel, nowMs:Float):Void {
		if (!anyOverflow) {
			return;
		}
		if (marqueeStartMs == 0) {
			marqueeStartMs = nowMs;
		}
		final elapsed = nowMs - marqueeStartMs;
		for (i in 0...marquees.length) {
			final metrics = marqueeMetrics[i];
			if (!Marquee.hasOverflow(metrics)) {
				continue;
			}
			final inner:Element = cast marquees[i].firstElementChild;
			inner.style.transform = "translateX(" + Marquee.frame(metrics, elapsed, i, Reset).translateX + "px)";
		}
	}

	// ── small helpers ────────────────────────────────────────────────

	inline function setVar(name:String, value:String):Void {
		device.style.setProperty(name, value);
	}

	inline function setText(e:Element, text:String):Void {
		if (e.textContent != text) {
			e.textContent = text;
		}
	}

	inline function syncEdit(input:InputElement, value:String):Void {
		if (input.value != value) {
			input.value = value;
		}
	}

	// ── inline SVG wheel glyphs (not icon fonts; spec: device-geometry) ──
	static inline final PREV_SVG = '<svg viewBox="0 0 24 16" width="20" height="14"><polygon points="14,1 5,8 14,15"/><polygon points="23,1 14,8 23,15"/></svg>';
	static inline final NEXT_SVG = '<svg viewBox="0 0 24 16" width="20" height="14"><polygon points="1,1 10,8 1,15"/><polygon points="10,1 19,8 10,15"/></svg>';
	static inline final PLAY_SVG = '<svg viewBox="0 0 24 16" width="20" height="14"><polygon points="2,1 2,15 6,15 6,1"/><polygon points="9,1 20,8 9,15"/></svg>';
}
