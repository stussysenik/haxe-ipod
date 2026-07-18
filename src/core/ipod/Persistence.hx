package core.ipod;

import core.ipod.Model;

/**
	Snapshot persistence over the core `Storage` port — a target-clean port of
	`ipod-state/storage.ts`, restricted to the `SongSnapshot` + saved-colours +
	last-battery keys (studio / panel-layout are deferred).

	Uses the reference's exact `ipodSnapshot*` keys and `schemaVersion: 2` so a
	snapshot authored in the original app parses here (import parity). JSON
	deserialization of untrusted stored data is the one place `Dynamic` is
	allowed in core — every field is type-checked before it enters the model.
**/
class Persistence {
	public static inline final KEY_SNAPSHOT = "ipodSnapshotSongSnapshot";
	public static inline final KEY_EXPORT_COUNTER = "ipodSnapshotExportCounter";
	public static inline final KEY_LAST_BATTERY = "ipodSnapshotLastBattery";
	public static inline final KEY_COLORS_CASE = "ipodSnapshotCaseCustomColors";
	public static inline final KEY_COLORS_BG = "ipodSnapshotBgCustomColors";
	public static inline final KEY_COLORS_RING = "ipodSnapshotRingCustomColors";
	public static inline final KEY_COLORS_CENTER = "ipodSnapshotCenterCustomColors";

	// ── Dynamic field guards (JSON boundary) ─────────────────────────

	static function parse(raw:Null<String>):Null<Dynamic> {
		if (raw == null) {
			return null;
		}
		return try haxe.Json.parse(raw) catch (_) null;
	}

	static inline function field(d:Dynamic, name:String):Dynamic {
		return d == null ? null : Reflect.field(d, name);
	}

	static function str(d:Dynamic, name:String):Null<String> {
		final v = field(d, name);
		return Std.isOfType(v, String) ? (v : String) : null;
	}

	static function num(d:Dynamic, name:String):Null<Float> {
		final v = field(d, name);
		return Std.isOfType(v, Float) ? (v : Float) : null;
	}

	static function boolOf(d:Dynamic, name:String):Null<Bool> {
		final v = field(d, name);
		return Std.isOfType(v, Bool) ? (v : Bool) : null;
	}

	static inline function floorInt(f:Float):Int {
		return Std.int(Math.floor(f));
	}

	static function hex(d:Dynamic, name:String):Null<String> {
		final v = str(d, name);
		return (v != null && Color.validateHex(v)) ? v : null;
	}

	// ── metadata validation (port of isSongMetadata) ─────────────────

	static function readMetadata(d:Dynamic):Null<SongMetadata> {
		final title = str(d, "title");
		final artist = str(d, "artist");
		final album = str(d, "album");
		final artwork = str(d, "artwork");
		final duration = num(d, "duration");
		final currentTime = num(d, "currentTime");
		final rating = num(d, "rating");
		final trackNumber = num(d, "trackNumber");
		final totalTracks = num(d, "totalTracks");
		if (title == null || artist == null || album == null || artwork == null || duration == null || currentTime == null || rating == null
			|| trackNumber == null || totalTracks == null) {
			return null;
		}
		return {
			title: title,
			artist: artist,
			album: album,
			artwork: artwork,
			duration: floorInt(duration),
			currentTime: floorInt(currentTime),
			rating: floorInt(rating),
			trackNumber: floorInt(trackNumber),
			totalTracks: floorInt(totalTracks),
		};
	}

	// ── snapshot load (port of loadSongSnapshot) ─────────────────────

	/**
		Parse the stored snapshot, or `null` if absent/corrupt/invalid. Applies
		the reference legacy fallbacks (ring/center→"", edge→back→default,
		bezel→default, hardwarePreset/interactionModel/screen→defaults).
	**/
	public static function loadSnapshot(storage:Storage):Null<SongSnapshot> {
		final root = parse(storage.getItem(KEY_SNAPSHOT));
		if (root == null) {
			return null;
		}
		final metadata = readMetadata(field(root, "metadata"));
		if (metadata == null) {
			return null;
		}
		final ui = field(root, "ui");
		if (ui == null) {
			return null;
		}
		// Required fields — reject snapshots missing the essentials.
		final skinColor = hex(ui, "skinColor");
		final bgColor = hex(ui, "bgColor");
		final viewModeRaw = str(ui, "viewMode");
		if (skinColor == null || bgColor == null || viewModeRaw == null) {
			return null;
		}

		final playback = readPlayback(metadata, field(root, "playback"), ui);
		final backColor = hex(ui, "backColor");
		final back = backColor == null ? Model.DEFAULT_BACK_COLOR : backColor;
		final ring = hex(ui, "ringColor");
		final center = hex(ui, "centerColor");
		final edge = hex(ui, "edgeColor");
		final bezel = hex(ui, "bezelColor");
		final playing = boolOf(ui, "isPlaying");
		final resolvedUi:UiState = {
			skinColor: skinColor,
			bgColor: bgColor,
			ringColor: ring == null ? "" : ring,
			centerColor: center == null ? "" : center,
			backColor: back,
			// Legacy: edge falls back to back (== default when back is absent).
			edgeColor: edge == null ? back : edge,
			bezelColor: bezel == null ? Model.DEFAULT_BEZEL_COLOR : bezel,
			viewMode: ViewMode.ofString(viewModeRaw),
			hardwarePreset: HardwarePresetId.ofString(str(ui, "hardwarePreset")),
			interactionModel: InteractionModel.ofString(str(ui, "interactionModel")),
			selectionKind: playback.selectionKind,
			rangeStartTime: playback.rangeStartTime,
			rangeEndTime: playback.rangeEndTime,
			osScreen: OsScreen.ofString(str(ui, "osScreen")),
			menuIndex: menuIndexOf(ui),
			osOriginalMenuSplit: splitOf(ui),
			isPlaying: playing == null ? false : playing,
			batteryLevel: batteryOf(ui),
			batteryMode: BatteryMode.ofString(str(ui, "batteryMode")),
		};

		final outMeta = Reflect.copy(metadata);
		outMeta.currentTime = playback.currentTime;
		outMeta.duration = playback.duration;
		return {
			schemaVersion: Model.SONG_SNAPSHOT_SCHEMA_VERSION,
			metadata: outMeta,
			ui: resolvedUi,
			playback: playback,
		};
	}

	static function menuIndexOf(ui:Dynamic):Int {
		final v = num(ui, "menuIndex");
		return v == null ? 0 : (floorInt(v) < 0 ? 0 : floorInt(v));
	}

	static function splitOf(ui:Dynamic):Float {
		final v = num(ui, "osOriginalMenuSplit");
		return v == null ? Model.DEFAULT_OS_ORIGINAL_MENU_SPLIT : Math.min(Math.max(v, Model.MIN_MENU_SPLIT), Model.MAX_MENU_SPLIT);
	}

	static function batteryOf(ui:Dynamic):Float {
		final v = num(ui, "batteryLevel");
		return v == null ? 1.0 : v;
	}

	/** Port of `normalizePlaybackSnapshot`. **/
	static function readPlayback(metadata:SongMetadata, pb:Dynamic, ui:Dynamic):PlaybackSnapshot {
		final durRaw = num(pb, "duration");
		final duration = Std.int(Math.max(1, durRaw == null ? metadata.duration : floorInt(durRaw)));
		final ctRaw = num(pb, "currentTime");
		final currentTime = Std.int(Math.min(Math.max(ctRaw == null ? metadata.currentTime : floorInt(ctRaw), 0), duration));

		final skRaw = str(pb, "selectionKind");
		final selectionKind = skRaw == "range"
			|| skRaw == "moment" ? SelectionKind.ofString(skRaw) : SelectionKind.ofString(str(ui, "selectionKind"));

		if (selectionKind == Range) {
			final rsRaw = num(pb, "rangeStartTime");
			final rs = Std.int(Math.min(Math.max(rsRaw == null ? currentTime : floorInt(rsRaw), 0), duration));
			final reRaw = num(pb, "rangeEndTime");
			final re = Std.int(Math.min(Math.max(reRaw == null ? currentTime + 15 : floorInt(reRaw), rs), duration));
			return {
				currentTime: currentTime,
				duration: duration,
				selectionKind: Range,
				rangeStartTime: rs,
				rangeEndTime: re
			};
		}
		return {
			currentTime: currentTime,
			duration: duration,
			selectionKind: Moment,
			rangeStartTime: null,
			rangeEndTime: null
		};
	}

	// ── snapshot save (port of saveSongSnapshot) ─────────────────────

	public static function saveSnapshot(storage:Storage, snapshot:SongSnapshot):Void {
		storage.setItem(KEY_SNAPSHOT, haxe.Json.stringify(snapshot));
	}

	// ── saved colours (per-target keys) ──────────────────────────────

	static function colorKey(target:ColorTarget):String {
		return switch (target) {
			case Case: KEY_COLORS_CASE;
			case Bg: KEY_COLORS_BG;
			case Ring: KEY_COLORS_RING;
			case Center: KEY_COLORS_CENTER;
		}
	}

	static function readColorList(storage:Storage, target:ColorTarget):Array<String> {
		final parsed = parse(storage.getItem(colorKey(target)));
		if (parsed == null || !Std.isOfType(parsed, Array)) {
			return [];
		}
		final arr:Array<Dynamic> = parsed;
		final out:Array<String> = [];
		for (v in arr) {
			if (Std.isOfType(v, String) && Color.validateHex(v) && out.length < Model.MAX_SAVED_COLORS) {
				out.push(v);
			}
		}
		return out;
	}

	public static function loadSavedColors(storage:Storage):SavedColorHistory {
		return {
			case_: readColorList(storage, Case),
			bg: readColorList(storage, Bg),
			ring: readColorList(storage, Ring),
			center: readColorList(storage, Center),
		};
	}

	public static function saveSavedColors(storage:Storage, history:SavedColorHistory):Void {
		storage.setItem(KEY_COLORS_CASE, haxe.Json.stringify(history.case_));
		storage.setItem(KEY_COLORS_BG, haxe.Json.stringify(history.bg));
		storage.setItem(KEY_COLORS_RING, haxe.Json.stringify(history.ring));
		storage.setItem(KEY_COLORS_CENTER, haxe.Json.stringify(history.center));
	}

	// ── last-exported battery (clamped [0.08, 1.0]) ──────────────────

	public static function saveLastBattery(storage:Storage, level:Float):Void {
		storage.setItem(KEY_LAST_BATTERY, Std.string(Battery.clampPersisted(level)));
	}

	public static function loadLastBattery(storage:Storage):Float {
		final raw = storage.getItem(KEY_LAST_BATTERY);
		if (raw == null) {
			final snap = loadSnapshot(storage);
			return snap == null ? 1.0 : snap.ui.batteryLevel;
		}
		final parsed = Std.parseFloat(raw);
		if (Math.isNaN(parsed)) {
			final snap = loadSnapshot(storage);
			return snap == null ? 1.0 : snap.ui.batteryLevel;
		}
		return Battery.clampPersisted(parsed);
	}

	// ── whole-model save / load / reset ──────────────────────────────

	/** Persist the full authored state (snapshot + colours + battery). **/
	public static function saveModel(storage:Storage, model:WorkbenchModel):Void {
		saveSnapshot(storage, Reducer.buildSongSnapshot(model));
		saveSavedColors(storage, model.savedColors);
		saveLastBattery(storage, model.interaction.batteryLevel);
	}

	/**
		Load the persisted model, or `fallback` (the seed) when nothing valid is
		stored. Saved-colour history is layered on from its own keys.
	**/
	public static function loadModel(storage:Storage, fallback:WorkbenchModel):WorkbenchModel {
		final snapshot = loadSnapshot(storage);
		final base = snapshot == null ? fallback : Reducer.applySongSnapshotToModel(fallback, snapshot);
		return {
			metadata: base.metadata,
			playback: base.playback,
			presentation: base.presentation,
			interaction: base.interaction,
			savedColors: loadSavedColors(storage),
		};
	}

	/** Clear every owned key — the RESET action restores defaults. **/
	public static function reset(storage:Storage):Void {
		for (k in [
			KEY_SNAPSHOT,
			KEY_EXPORT_COUNTER,
			KEY_LAST_BATTERY,
			KEY_COLORS_CASE,
			KEY_COLORS_BG,
			KEY_COLORS_RING,
			KEY_COLORS_CENTER
		]) {
			storage.removeItem(k);
		}
	}
}
