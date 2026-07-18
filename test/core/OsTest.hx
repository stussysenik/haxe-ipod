package core;

import utest.Assert;
import utest.Test;
import core.ipod.Model;
import core.ipod.Reducer;
import core.ipod.Intent;
import core.ipod.Os;

/** Phase 4: iPod OS navigation machine (spec: click-wheel, ipod-os). **/
class OsTest extends Test {
	/** Apply an OsResult's intents to a model. **/
	static function apply(m:WorkbenchModel, r:OsResult):WorkbenchModel {
		var out = m;
		for (i in r.intents) {
			out = Reducer.reduce(out, i);
		}
		return out;
	}

	static function hasEffect(r:OsResult, pred:OsEffect->Bool):Bool {
		for (e in r.effects) {
			if (pred(e)) {
				return true;
			}
		}
		return false;
	}

	static function nowPlaying():WorkbenchModel {
		return Reducer.reduce(Model.createInitial(), SetOsScreen(NowPlaying));
	}

	static function onMenu():WorkbenchModel {
		return Reducer.reduce(Model.createInitial(), SetOsScreen(Menu));
	}

	// ── menu (spec: click-wheel) ─────────────────────────────────────

	function testNineMenuItems() {
		Assert.equals(9, Os.MENU_ITEMS.length);
		Assert.equals("music", Os.MENU_ITEMS[0].id);
		Assert.equals("about", Os.MENU_ITEMS[8].id);
	}

	function testMenuWheelWrapsForward() {
		var m = Reducer.reduce(onMenu(), SetOsMenuIndex(8));
		final r = Os.onWheelTick(m, 1);
		Assert.isTrue(hasEffect(r, e -> e.match(PlayClick)));
		m = apply(m, r);
		Assert.equals(0, m.interaction.menuIndex);
	}

	function testMenuSelectMusicOpensNowPlaying() {
		var m = Reducer.reduce(onMenu(), SetOsMenuIndex(0)); // music
		m = apply(m, Os.onButton(m, Center));
		Assert.equals("now-playing", (m.interaction.osScreen : String));
	}

	function testMenuSelectSettingsEmitsEffect() {
		final m = Reducer.reduce(onMenu(), SetOsMenuIndex(5)); // settings
		final r = Os.onButton(m, Center);
		Assert.isTrue(hasEffect(r, e -> e.match(OpenSettings)));
		Assert.equals(0, r.intents.length);
	}

	function testMenuSelectStubEmitsNotice() {
		final m = Reducer.reduce(onMenu(), SetOsMenuIndex(8)); // about
		final r = Os.onButton(m, Center);
		Assert.isTrue(hasEffect(r, e -> switch e {
			case Notice(_): true;
			case _: false;
		}));
	}

	function testMenuPlayPauseJumpsToNowPlaying() {
		final m = onMenu();
		final after = apply(m, Os.onButton(m, PlayPause));
		Assert.equals("now-playing", (after.interaction.osScreen : String));
	}

	// ── now playing (spec: click-wheel) ──────────────────────────────

	function testWheelSeekStepIsTwoSeconds() {
		// Spec scenario: t=100, one clockwise tick → 102.
		var m = Reducer.reduce(nowPlaying(), UpdateCurrentTime(100));
		m = apply(m, Os.onWheelTick(m, 1));
		Assert.equals(102, m.metadata.currentTime);
	}

	function testPrevNextSkipFifteenSeconds() {
		var m = Reducer.reduce(nowPlaying(), UpdateCurrentTime(100));
		final next = apply(m, Os.onButton(m, Next));
		Assert.equals(115, next.metadata.currentTime);
		final prev = apply(m, Os.onButton(m, Prev));
		Assert.equals(85, prev.metadata.currentTime);
	}

	function testSeekClampsAtBounds() {
		var m = Reducer.reduce(nowPlaying(), UpdateCurrentTime(250)); // duration 252
		final next = apply(m, Os.onButton(m, Next)); // +15 clamped to 252
		Assert.equals(252, next.metadata.currentTime);
	}

	function testCenterTogglesEditMode() {
		var m = nowPlaying();
		Assert.isFalse(m.interaction.isNowPlayingEditable);
		m = apply(m, Os.onButton(m, Center));
		Assert.isTrue(m.interaction.isNowPlayingEditable);
		m = apply(m, Os.onButton(m, Center));
		Assert.isFalse(m.interaction.isNowPlayingEditable);
	}

	function testPlayPauseTogglesPlaybackWithNotice() {
		final m = nowPlaying();
		final r = Os.onButton(m, PlayPause);
		Assert.isTrue(hasEffect(r, e -> switch e {
			case Notice("Playing"): true;
			case _: false;
		}));
		Assert.isTrue(apply(m, r).interaction.isPlaying);
	}

	// ── Menu button + interaction models (spec: ipod-os) ─────────────

	function testMenuButtonAuthenticExitsEditAndReturns() {
		// ipod-os mode, editing, on Now Playing → back to menu, edit off.
		var m = Reducer.reduce(nowPlaying(), SetInteractionModel(IpodOs));
		m = Reducer.reduce(m, SetOsScreen(NowPlaying));
		m = Reducer.reduce(m, SetOsNowPlayingEditable(true));
		m = apply(m, Os.onButton(m, MenuButton));
		Assert.equals("menu", (m.interaction.osScreen : String));
		Assert.isFalse(m.interaction.isNowPlayingEditable);
	}

	function testMenuButtonDirectToggles() {
		// Direct mode (seed): Menu button flips screen.
		var m = nowPlaying(); // interactionModel Direct
		m = apply(m, Os.onButton(m, MenuButton));
		Assert.equals("menu", (m.interaction.osScreen : String));
		m = apply(m, Os.onButton(m, MenuButton));
		Assert.equals("now-playing", (m.interaction.osScreen : String));
	}
}
