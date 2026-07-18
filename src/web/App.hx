package web;

import js.Browser;
import js.html.Element;
import core.ipod.Model;
import core.ipod.Reducer;
import core.ipod.Intent;
import core.ipod.Os;
import core.ipod.Battery;
import core.ipod.Persistence;
import core.ipod.Storage;

/**
	The shell controller — the unidirectional loop (design D3). Holds the
	immutable model, dispatches `Intent`s through the pure reducer, runs
	`OsEffect`s (sound / settings / notices), drives the playback tick and solar
	battery timers, persists on every change, and repaints via the renderer.
**/
class App {
	var model:WorkbenchModel;
	final storage:Storage;
	final renderer:Renderer;
	final audio:Audio;
	final toolbox:Toolbox;
	final notice:Element;

	var playTimer:Int = -1;
	var solarTimer:Int = -1;
	var noticeTimer:Int = -1;
	var lastBattery:Float;

	public function new(mount:Element) {
		storage = new BrowserStorage();
		model = Persistence.loadModel(storage, Model.createInitial());
		lastBattery = Persistence.loadLastBattery(storage);

		audio = new Audio();
		renderer = new Renderer(mount);
		renderer.onIntent = dispatch;
		renderer.onArtwork = data -> dispatch(UpdateArtwork(data));

		toolbox = new Toolbox(dispatch, () -> model);
		mount.querySelector(".stage").appendChild(toolbox.root);

		notice = Dom.el("div", "notice");
		notice.setAttribute("hidden", "true");
		mount.querySelector(".stage").appendChild(notice);

		buildModeSwitch(mount.querySelector(".stage"));
		new Input(renderer, onWheelTick, onButton);

		renderer.update(model);
		syncTimers();
		startAnimation();
	}

	// ── dispatch loop ────────────────────────────────────────────────

	public function dispatch(intent:Intent):Void {
		model = Reducer.reduce(model, intent);
		Persistence.saveModel(storage, model);
		renderer.update(model);
		syncTimers();
	}

	function applyOs(result:OsResult):Void {
		for (i in result.intents) {
			dispatch(i);
		}
		for (e in result.effects) {
			switch (e) {
				case PlayClick:
					audioClick();
				case Notice(message):
					showNotice(message);
				case OpenSettings:
					toolbox.show();
			}
		}
	}

	function onWheelTick(direction:Int):Void {
		applyOs(Os.onWheelTick(model, direction));
	}

	function onButton(button:OsButton):Void {
		if (button == Center) {
			audio.mechanical();
		}
		applyOs(Os.onButton(model, button));
	}

	inline function audioClick():Void {
		audio.click();
	}

	// ── timers (side effects live here, never in the reducer) ────────

	function syncTimers():Void {
		// Playback tick: advance 1 s while playing.
		if (model.interaction.isPlaying && playTimer == -1) {
			playTimer = Browser.window.setInterval(() -> dispatch(Tick), 1000);
		} else if (!model.interaction.isPlaying && playTimer != -1) {
			Browser.window.clearInterval(playTimer);
			playTimer = -1;
		}

		// Solar drain: recompute every 10 s in solar mode.
		final solar = model.interaction.batteryMode == Solar;
		if (solar && solarTimer == -1) {
			solarTimer = Browser.window.setInterval(() -> {
				final level = Battery.solarLevel(lastBattery, model.metadata.currentTime, model.metadata.duration);
				dispatch(SetBatteryLevel(level));
			}, Battery.SOLAR_INTERVAL_MS);
		} else if (!solar && solarTimer != -1) {
			Browser.window.clearInterval(solarTimer);
			solarTimer = -1;
		}
	}

	function showNotice(message:String):Void {
		notice.textContent = message;
		notice.removeAttribute("hidden");
		if (noticeTimer != -1) {
			Browser.window.clearTimeout(noticeTimer);
		}
		noticeTimer = Browser.window.setTimeout(() -> notice.setAttribute("hidden", "true"), 1400);
	}

	// ── view-mode switcher ───────────────────────────────────────────

	function buildModeSwitch(stage:Element):Void {
		final bar = Dom.el("div", "mode-switch");
		for (mode in [
			{v: "flat", l: "Flat"},
			{v: "focus", l: "Focus"},
			{v: "preview", l: "Preview"},
			{v: "ascii", l: "ASCII"}
		]) {
			final b = Dom.el("button", "mode-btn", mode.l);
			final v = mode.v;
			b.addEventListener("click", _ -> dispatch(SetViewMode(core.ipod.Model.ViewMode.ofString(v))));
			bar.appendChild(b);
		}
		final colorsBtn = Dom.el("button", "mode-btn", "Colours");
		colorsBtn.addEventListener("click", _ -> toolbox.toggle());
		bar.appendChild(colorsBtn);
		stage.appendChild(bar);
	}

	// ── marquee animation loop ───────────────────────────────────────

	function startAnimation():Void {
		function frame(ts:Float):Void {
			renderer.animate(model, ts);
			Browser.window.requestAnimationFrame(frame);
		}
		Browser.window.requestAnimationFrame(frame);
	}
}
