package core;

import utest.Assert;
import utest.Test;
import core.ipod.Model;
import core.ipod.Reducer;
import core.ipod.Intent;
import core.ipod.Storage;
import core.ipod.Persistence;

/** Phase 7: snapshot persistence over the in-memory Storage fake, so the same
	logic is proven on interp / node / hl (spec: persistence). **/
class PersistenceTest extends Test {
	function testRoundTrip() {
		final store = new MemoryStorage();
		var m = Model.createInitial();
		m = Reducer.reduce(m, UpdateTitle("Round"));
		m = Reducer.reduce(m, SetSkinColor("#abcdef"));
		m = Reducer.reduce(m, SetViewMode(Focus));
		m = Reducer.reduce(m, SetOsScreen(Menu));
		m = Reducer.reduce(m, SetBatteryLevel(0.5));
		m = Reducer.reduce(m, SaveCustomColor(Case, "#123456"));
		Persistence.saveModel(store, m);

		final loaded = Persistence.loadModel(store, Model.createInitial());
		Assert.equals("Round", loaded.metadata.title);
		Assert.equals("#abcdef", loaded.presentation.skinColor);
		Assert.equals("focus", (loaded.presentation.viewMode : String));
		Assert.equals("menu", (loaded.interaction.osScreen : String));
		Assert.floatEquals(0.5, loaded.interaction.batteryLevel);
		Assert.equals("#123456", loaded.savedColors.case_[0]);
	}

	function testCorruptSnapshotFallsBackToSeed() {
		final store = new MemoryStorage();
		store.setItem(Persistence.KEY_SNAPSHOT, "{ truncated json");
		final loaded = Persistence.loadModel(store, Model.createInitial());
		// Boots the seed, does not throw.
		Assert.equals("Chamakay", loaded.metadata.title);
	}

	function testMissingSnapshotFallsBack() {
		final store = new MemoryStorage();
		final loaded = Persistence.loadModel(store, Model.createInitial());
		Assert.equals("Chamakay", loaded.metadata.title);
	}

	function testMalformedMetadataRejected() {
		final store = new MemoryStorage();
		// Missing numeric fields → invalid metadata → null snapshot.
		store.setItem(Persistence.KEY_SNAPSHOT, '{"metadata":{"title":"x"},"ui":{"skinColor":"#111111","bgColor":"#222222","viewMode":"flat"}}');
		Assert.isNull(Persistence.loadSnapshot(store));
	}

	function testOriginalSnapshotImportsWithLegacyFallbacks() {
		final store = new MemoryStorage();
		// A reference snapshot predating the edge/bezel zones (both absent).
		final json = '{"schemaVersion":2,'
			+
			'"metadata":{"title":"Imported","artist":"A","album":"B","artwork":"/x.png","duration":200,"currentTime":10,"rating":3,"trackNumber":1,"totalTracks":5},'
			+ '"ui":{"skinColor":"#123456","bgColor":"#654321","viewMode":"flat","backColor":"#cfd3d7","hardwarePreset":"classic-2008-black"},'
			+ '"playback":{"currentTime":10,"duration":200,"selectionKind":"moment","rangeStartTime":null,"rangeEndTime":null}}';
		store.setItem(Persistence.KEY_SNAPSHOT, json);

		final snap = Persistence.loadSnapshot(store);
		Assert.notNull(snap);
		Assert.equals("Imported", snap.metadata.title);
		Assert.equals("#cfd3d7", snap.ui.edgeColor); // edge → back
		Assert.equals("#0a0a0a", snap.ui.bezelColor); // → default bezel
		Assert.equals("", snap.ui.ringColor); // missing → derive sentinel
		Assert.equals("classic-2008-black", (snap.ui.hardwarePreset : String));
	}

	function testSnapshotClampsOutOfRange() {
		final store = new MemoryStorage();
		// currentTime beyond duration, rating over max.
		final json = '{"schemaVersion":2,'
			+
			'"metadata":{"title":"Clamp","artist":"A","album":"B","artwork":"/x.png","duration":100,"currentTime":9999,"rating":12,"trackNumber":1,"totalTracks":5},'
			+ '"ui":{"skinColor":"#123456","bgColor":"#654321","viewMode":"flat"},'
			+ '"playback":{"currentTime":9999,"duration":100,"selectionKind":"moment","rangeStartTime":null,"rangeEndTime":null}}';
		store.setItem(Persistence.KEY_SNAPSHOT, json);
		final model = Persistence.loadModel(store, Model.createInitial());
		Assert.equals(100, model.metadata.currentTime); // clamped to duration
		Assert.equals(5, model.metadata.rating); // clamped to max
	}

	function testSavedColorsRoundTripAndHexFilter() {
		final store = new MemoryStorage();
		final history:core.ipod.Model.SavedColorHistory = {
			case_: ["#111111", "#222222"],
			bg: ["#333333"],
			ring: [],
			center: [],
		};
		Persistence.saveSavedColors(store, history);
		final loaded = Persistence.loadSavedColors(store);
		Assert.equals(2, loaded.case_.length);
		Assert.equals("#111111", loaded.case_[0]);
		Assert.equals("#333333", loaded.bg[0]);

		// Corrupt list with a non-hex entry is filtered on load.
		store.setItem(Persistence.KEY_COLORS_RING, '["#abc","not-a-color","#def"]');
		Assert.equals(2, Persistence.loadSavedColors(store).ring.length);
	}

	function testLastBatteryClamp() {
		final store = new MemoryStorage();
		Persistence.saveLastBattery(store, 2.0);
		Assert.floatEquals(1.0, Persistence.loadLastBattery(store));
		Persistence.saveLastBattery(store, 0.01);
		Assert.floatEquals(0.08, Persistence.loadLastBattery(store));
	}

	function testResetClearsKeys() {
		final store = new MemoryStorage();
		Persistence.saveModel(store, Reducer.reduce(Model.createInitial(), UpdateTitle("Gone")));
		Persistence.reset(store);
		Assert.isNull(Persistence.loadSnapshot(store));
		Assert.equals("Chamakay", Persistence.loadModel(store, Model.createInitial()).metadata.title);
	}
}
