package core;

import utest.Assert;
import utest.Test;
import core.ipod.Model;
import core.ipod.Presets;
import core.ipod.Reducer;
import core.ipod.Intent;

/** Phase 2: normalization clamps, reducer purity, tick wrap, golden sequences. **/
class ReducerTest extends Test {
	static function json(v:Dynamic):String {
		return haxe.Json.stringify(v);
	}

	function testSeedFixture() {
		final m = Model.createInitial();
		Assert.equals("Chamakay", m.metadata.title);
		Assert.equals("Blood Orange", m.metadata.artist);
		Assert.equals("Cupid Deluxe", m.metadata.album);
		Assert.equals(252, m.metadata.duration);
		Assert.equals(47, m.metadata.currentTime);
		Assert.equals(4, m.metadata.rating);
		Assert.equals(2, m.metadata.trackNumber);
		Assert.equals(12, m.metadata.totalTracks);
		// Default preset colours (classic-2008-black / Noir).
		Assert.equals("#1b1818", m.presentation.skinColor);
		Assert.equals("#0048FF", m.presentation.bgColor);
		Assert.equals("#313030", m.presentation.ringColor);
		Assert.equals("#141212", m.presentation.centerColor);
		Assert.equals("classic-2008-black", (m.presentation.hardwarePreset : String));
	}

	// ── clamp table (spec: multi-target-core / device-geometry) ──────

	function testClampCurrentTimeAndRating() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, UpdateCurrentTime(9999));
		m = Reducer.reduce(m, UpdateRating(12));
		Assert.equals(252, m.metadata.currentTime);
		Assert.equals(252, m.playback.currentTime); // playback synced from metadata
		Assert.equals(5, m.metadata.rating);
	}

	function testClampNegativeAndFloors() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, UpdateCurrentTime(-40));
		Assert.equals(0, m.metadata.currentTime);
		m = Reducer.reduce(m, UpdateRating(-3));
		Assert.equals(0, m.metadata.rating);
	}

	function testClampDurationFloorAndCascade() {
		var m = Model.createInitial();
		// Duration below 1 clamps to 1, which re-clamps currentTime into [0,1].
		m = Reducer.reduce(m, UpdateDuration(0));
		Assert.equals(1, m.metadata.duration);
		Assert.equals(1, m.metadata.currentTime); // was 47, now clamped to new duration
		Assert.equals(1, m.playback.duration);
	}

	function testClampTrackNumberToTotal() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, UpdateTrackNumber(99));
		Assert.equals(12, m.metadata.trackNumber); // capped at totalTracks
		m = Reducer.reduce(m, UpdateTrackNumber(0));
		Assert.equals(1, m.metadata.trackNumber); // floored at 1
	}

	function testClampTotalTracksPullsTrackNumberDown() {
		var m = Model.createInitial(); // track 2 of 12
		m = Reducer.reduce(m, UpdateTotalTracks(1));
		Assert.equals(1, m.metadata.totalTracks);
		Assert.equals(1, m.metadata.trackNumber); // 2 clamped down to new total
	}

	function testClampBatteryLevel() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, SetBatteryLevel(2.5));
		Assert.floatEquals(1.0, m.interaction.batteryLevel);
		m = Reducer.reduce(m, SetBatteryLevel(-1.0));
		Assert.floatEquals(0.0, m.interaction.batteryLevel);
	}

	function testClampMenuSplit() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, SetOsOriginalMenuSplit(0.95));
		Assert.floatEquals(0.7, m.interaction.osOriginalMenuSplit);
		m = Reducer.reduce(m, SetOsOriginalMenuSplit(0.1));
		Assert.floatEquals(0.4, m.interaction.osOriginalMenuSplit);
	}

	function testMenuIndexNeverNegativeAfterNormalize() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, SetOsMenuIndex(-5));
		Assert.equals(0, m.interaction.menuIndex);
	}

	// ── purity (spec: multi-target-core) ─────────────────────────────

	function testReducerPurityAndDeterminism() {
		final seed = Model.createInitial();
		final before = json(seed);
		final r1 = Reducer.reduce(seed, UpdateTitle("Uncle ACE"));
		final r2 = Reducer.reduce(seed, UpdateTitle("Uncle ACE"));
		Assert.equals(json(r1), json(r2)); // deterministic
		Assert.equals(before, json(seed)); // input untouched
		Assert.equals("Uncle ACE", r1.metadata.title);
	}

	// ── simulated playback (spec: multi-target-core) ─────────────────

	function testTickAdvances() {
		var m = Model.createInitial(); // currentTime 47
		m = Reducer.reduce(m, Tick);
		Assert.equals(48, m.metadata.currentTime);
		Assert.equals(48, m.playback.currentTime);
	}

	function testTickWrapsAtEnd() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, UpdateCurrentTime(252)); // at duration
		m = Reducer.reduce(m, Tick);
		Assert.equals(0, m.metadata.currentTime); // (252+1) % (252+1) == 0
	}

	// ── golden intent sequences ──────────────────────────────────────

	function testMenuCycleWrapsForward() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, SetOsMenuIndex(8)); // last of 9
		m = Reducer.reduce(m, CycleOsMenu(1, 9));
		Assert.equals(0, m.interaction.menuIndex); // wrapped to first
	}

	function testMenuCycleWrapsBackward() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, SetOsMenuIndex(0));
		m = Reducer.reduce(m, CycleOsMenu(-1, 9));
		Assert.equals(8, m.interaction.menuIndex); // wrapped to last
	}

	function testInteractionModelSwitchResetsScreen() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, SetInteractionModel(IpodOs));
		Assert.equals("menu", (m.interaction.osScreen : String));
		Assert.isFalse(m.interaction.isPlaying);
		m = Reducer.reduce(m, SetInteractionModel(Direct));
		Assert.equals("now-playing", (m.interaction.osScreen : String));
	}

	function testHardwarePresetSwapsFinish() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, SetHardwarePreset(Classic2008Silver));
		Assert.equals("classic-2008-silver", (m.presentation.hardwarePreset : String));
		Assert.equals("#E8E8E8", m.presentation.skinColor);
		Assert.equals("#FFFFFF", m.presentation.bgColor);
		Assert.equals("", m.presentation.ringColor); // cleared for re-derivation
		Assert.equals(Model.DEFAULT_BACK_COLOR, m.presentation.backColor);
	}

	function testSavedColorHistoryCapAndDedup() {
		var m = Model.createInitial();
		for (hex in ["#111111", "#222222", "#333333", "#444444", "#555555", "#666666"]) {
			m = Reducer.reduce(m, SaveCustomColor(Case, hex));
		}
		Assert.equals(6, m.savedColors.case_.length);
		Assert.equals("#666666", m.savedColors.case_[0]); // most recent first
		// 7th distinct entry drops the oldest, stays capped at 6.
		m = Reducer.reduce(m, SaveCustomColor(Case, "#777777"));
		Assert.equals(6, m.savedColors.case_.length);
		Assert.equals("#777777", m.savedColors.case_[0]);
		Assert.equals(-1, m.savedColors.case_.indexOf("#111111")); // oldest gone
		// Re-applying an existing colour moves it to front without growing.
		m = Reducer.reduce(m, SaveCustomColor(Case, "#333333"));
		Assert.equals(6, m.savedColors.case_.length);
		Assert.equals("#333333", m.savedColors.case_[0]);
	}

	function testResetRestoresSeed() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, UpdateTitle("changed"));
		m = Reducer.reduce(m, SetViewMode(Ascii));
		m = Reducer.reduce(m, ResetModel);
		Assert.equals(json(Model.createInitial()), json(m));
	}

	function testSnapshotRoundTripThroughReducer() {
		var m = Model.createInitial();
		m = Reducer.reduce(m, UpdateTitle("Chosen"));
		m = Reducer.reduce(m, SetSkinColor("#abcdef"));
		m = Reducer.reduce(m, SetViewMode(Focus));
		final snap = Reducer.buildSongSnapshot(m);
		Assert.equals(Model.SONG_SNAPSHOT_SCHEMA_VERSION, snap.schemaVersion);
		final restored = Reducer.reduce(Model.createInitial(), ApplySongSnapshot(snap));
		Assert.equals("Chosen", restored.metadata.title);
		Assert.equals("#abcdef", restored.presentation.skinColor);
		Assert.equals("focus", (restored.presentation.viewMode : String));
	}
}
