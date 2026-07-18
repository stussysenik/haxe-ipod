package core.ipod;

import core.ipod.Model;
import core.ipod.Intent;

/** The five physical controls. **/
enum OsButton {
	MenuButton;
	Prev;
	Next;
	PlayPause;
	Center;
}

/** Side effects the shell performs; the reducer never does (design D3). **/
enum OsEffect {
	PlayClick;
	Notice(message:String);
	OpenSettings;
}

/** A menu row. **/
typedef MenuItem = {
	id:String,
	label:String,
};

/** A control decision: intents to dispatch + effects for the shell to run. **/
typedef OsResult = {
	intents:Array<Intent>,
	effects:Array<OsEffect>,
};

/**
	The iPod OS navigation machine — a pure port of
	`use-ipod-click-wheel-controls.ts`. Maps wheel ticks and button presses to
	`Intent`s (+ effect descriptors) per screen and interaction model. No React,
	no dispatch, no side effects: the shell applies the result.
**/
class Os {
	/** Canonical 9-item classic menu, in reference order. **/
	public static final MENU_ITEMS:Array<MenuItem> = [
		{id: "music", label: "Music"},
		{id: "videos", label: "Videos"},
		{id: "photos", label: "Photos"},
		{id: "podcasts", label: "Podcasts"},
		{id: "extras", label: "Extras"},
		{id: "settings", label: "Settings"},
		{id: "shuffle-songs", label: "Shuffle Songs"},
		{id: "now-playing", label: "Now Playing"},
		{id: "about", label: "About"},
	];

	/** Seek steps (seconds): wheel tick vs Prev/Next skip. **/
	public static inline final WHEEL_SEEK_STEP = 2;

	public static inline final SKIP_STEP = 15;

	static inline function result(intents:Array<Intent>, effects:Array<OsEffect>):OsResult {
		return {intents: intents, effects: effects};
	}

	static inline function none():OsResult {
		return {intents: [], effects: []};
	}

	static inline function isAuthentic(m:WorkbenchModel):Bool {
		return m.interaction.interactionModel != Direct;
	}

	static inline function clampTime(t:Int, duration:Int):Int {
		return t < 0 ? 0 : (t > duration ? duration : t);
	}

	/** A wheel tick (direction ±1): cycle the menu, or seek 2 s on Now Playing. **/
	public static function onWheelTick(m:WorkbenchModel, direction:Int):OsResult {
		if (m.interaction.osScreen == Menu) {
			return result([CycleOsMenu(direction, MENU_ITEMS.length)], [PlayClick]);
		}
		final next = clampTime(m.metadata.currentTime + direction * WHEEL_SEEK_STEP, m.metadata.duration);
		if (next != m.metadata.currentTime) {
			return result([UpdateCurrentTime(next)], [PlayClick]);
		}
		return none();
	}

	static function seek(m:WorkbenchModel, direction:Int):OsResult {
		final next = clampTime(m.metadata.currentTime + direction * SKIP_STEP, m.metadata.duration);
		return result([UpdateCurrentTime(next)], [PlayClick]);
	}

	/** Select the highlighted menu row: open Now Playing, settings, or notice. **/
	public static function selectMenuItem(m:WorkbenchModel):OsResult {
		final idx = m.interaction.menuIndex;
		if (idx < 0 || idx >= MENU_ITEMS.length) {
			return none();
		}
		final item = MENU_ITEMS[idx];
		return switch (item.id) {
			case "music" | "now-playing" | "shuffle-songs":
				result([SetOsScreen(NowPlaying)], []);
			case "settings":
				result([], [OpenSettings]);
			case _:
				result([], [Notice('${item.label} is queued for the fuller OS pass')]);
		}
	}

	/** Map a button press to intents + effects for the current screen/model. **/
	public static function onButton(m:WorkbenchModel, button:OsButton):OsResult {
		final onMenu = m.interaction.osScreen == Menu;
		return switch (button) {
			case MenuButton:
				if (!isAuthentic(m)) {
					// Direct mode: toggle between the two screens.
					result([SetOsScreen(onMenu ? NowPlaying : Menu)], []);
				} else {
					// Authentic: leave edit mode and return to the menu.
					result([SetOsNowPlayingEditable(false), SetOsScreen(Menu)], []);
				}
			case Prev:
				onMenu ? result([CycleOsMenu(-1, MENU_ITEMS.length)], [PlayClick]) : seek(m, -1);
			case Next:
				onMenu ? result([CycleOsMenu(1, MENU_ITEMS.length)], [PlayClick]) : seek(m, 1);
			case PlayPause:
				if (onMenu) {
					result([SetOsScreen(NowPlaying)], []);
				} else {
					final willPlay = !m.interaction.isPlaying;
					result([ToggleIsPlaying], [PlayClick, Notice(willPlay ? "Playing" : "Paused")]);
				}
			case Center:
				onMenu ? selectMenuItem(m) : result([ToggleOsNowPlayingEditable], []);
		}
	}
}
