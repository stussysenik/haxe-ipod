package core.ipod;

import core.ipod.Presets;

/**
	The canonical iPod workbench model — a direct port of the reference
	`IpodWorkbenchModel` (`/data/v0-ipod/packages/lib/ipod-state/model.ts`),
	minus the `studio` (3D) and `panelLayout` slices, which are deferred to
	future proposals.

	Everything here is plain, JSON-serializable data (typedefs + string-backed
	enum abstracts) so a snapshot serializes to the exact reference shape.

	Immutability discipline: reducers never mutate a model in place. They clone
	the one slice they touch (`Reflect.copy`) and rebuild the model literal,
	sharing untouched slices by reference. Fields are left mutable only so the
	clone-then-set update pattern stays terse; the invariant is proven by the
	reducer-purity test (input model unchanged after `reduce`).
**/
/** Screen render mode. `3d` is parse-only (reference import compat); this port
	renders it as `flat`. Ordered to match the reference union. **/
enum abstract ViewMode(String) to String {
	var Flat = "flat";
	var ThreeD = "3d";
	var Focus = "focus";
	var Preview = "preview";
	var Ascii = "ascii";

	public static function ofString(s:String):ViewMode {
		return switch (s) {
			case "flat": Flat;
			case "3d": ThreeD;
			case "focus": Focus;
			case "preview": Preview;
			case "ascii": Ascii;
			case _: Flat;
		}
	}
}

/** How on-device input maps to intents. This change ships `direct` +
	`ipod-os`; `ipod-os-original` is retained for parity/import. **/
enum abstract InteractionModel(String) to String {
	var Direct = "direct";
	var IpodOs = "ipod-os";
	var IpodOsOriginal = "ipod-os-original";

	public static function ofString(s:String):InteractionModel {
		return switch (s) {
			case "ipod-os": IpodOs;
			case "ipod-os-original": IpodOsOriginal;
			case _: Direct;
		}
	}
}

/** Which OS screen is showing. **/
enum abstract OsScreen(String) to String {
	var Menu = "menu";
	var NowPlaying = "now-playing";

	public static function ofString(s:String):OsScreen {
		return s == "menu" ? Menu : NowPlaying;
	}
}

/** Battery drives itself (`manual`) or drains while playing (`solar`). **/
enum abstract BatteryMode(String) to String {
	var Manual = "manual";
	var Solar = "solar";

	public static function ofString(s:String):BatteryMode {
		return s == "solar" ? Solar : Manual;
	}
}

/** Export selection granularity (kept for snapshot parity; used by the
	export proposal). **/
enum abstract SelectionKind(String) to String {
	var Moment = "moment";
	var Range = "range";

	public static function ofString(s:String):SelectionKind {
		return s == "range" ? Range : Moment;
	}
}

/** Colour-editor targets. `case` writes `presentation.skinColor`; the rest
	map to the matching presentation field. **/
enum abstract ColorTarget(String) to String {
	var Case = "case";
	var Bg = "bg";
	var Ring = "ring";
	var Center = "center";
}

/** Song facts shown on Now Playing. Times/counts are integers — every
	reference interaction (tick, seek, skip, integer-seconds editor) is
	whole-valued, so this both matches behaviour and keeps JSON integer-clean. **/
typedef SongMetadata = {
	title:String,
	artist:String,
	album:String,
	artwork:String,
	duration:Int,
	currentTime:Int,
	rating:Int,
	trackNumber:Int,
	totalTracks:Int,
};

/** Playback slice: the simulated clock plus export-selection fields. **/
typedef PlaybackSnapshot = {
	currentTime:Int,
	duration:Int,
	selectionKind:SelectionKind,
	rangeStartTime:Null<Int>,
	rangeEndTime:Null<Int>,
};

/** Physical finish + view mode. Seven independent colour zones (theming spec). **/
typedef PresentationState = {
	skinColor:String,
	bgColor:String,
	ringColor:String,
	centerColor:String,
	backColor:String,
	edgeColor:String,
	bezelColor:String,
	viewMode:ViewMode,
	hardwarePreset:HardwarePresetId,
};

/** On-device OS state + battery. **/
typedef InteractionState = {
	interactionModel:InteractionModel,
	osScreen:OsScreen,
	menuIndex:Int,
	osOriginalMenuSplit:Float,
	isNowPlayingEditable:Bool,
	isPlaying:Bool,
	batteryLevel:Float,
	batteryMode:BatteryMode,
};

/** Per-target "Recent Custom" swatch history, most-recent first, capped. **/
typedef SavedColorHistory = {
	case_:Array<String>,
	bg:Array<String>,
	ring:Array<String>,
	center:Array<String>,
};

/** The whole authored state. **/
typedef WorkbenchModel = {
	metadata:SongMetadata,
	playback:PlaybackSnapshot,
	presentation:PresentationState,
	interaction:InteractionState,
	savedColors:SavedColorHistory,
};

/** Persisted UI slice, mirroring the reference `IpodUiState` for
	snapshot-compatible storage. **/
typedef UiState = {
	skinColor:String,
	bgColor:String,
	ringColor:String,
	centerColor:String,
	backColor:String,
	edgeColor:String,
	bezelColor:String,
	viewMode:ViewMode,
	hardwarePreset:HardwarePresetId,
	interactionModel:InteractionModel,
	selectionKind:SelectionKind,
	rangeStartTime:Null<Int>,
	rangeEndTime:Null<Int>,
	osScreen:OsScreen,
	menuIndex:Int,
	osOriginalMenuSplit:Float,
	isPlaying:Bool,
	batteryLevel:Float,
	batteryMode:BatteryMode,
};

/** Versioned snapshot, `schemaVersion: 2`, mirroring the reference
	`SongSnapshot`. **/
typedef SongSnapshot = {
	schemaVersion:Int,
	metadata:SongMetadata,
	ui:UiState,
	playback:PlaybackSnapshot,
};

/**
	Model constants + the seed fixture. The seed is the reference's Blood Orange
	"Chamakay" state on the default `classic-2008-black` (Noir) preset.
**/
class Model {
	public static inline final SONG_SNAPSHOT_SCHEMA_VERSION = 2;
	public static inline final MAX_SAVED_COLORS = 6;

	// Normalization bounds (mirrored by Reducer.normalize; named for the tests).
	public static inline final MIN_DURATION = 1;
	public static inline final MIN_RATING = 0;
	public static inline final MAX_RATING = 5;
	public static inline final MIN_MENU_SPLIT = 0.4;
	public static inline final MAX_MENU_SPLIT = 0.7;

	// Default finish for the two body parts not carried by presets.
	public static inline final DEFAULT_BACK_COLOR = "#cfd3d7";
	public static inline final DEFAULT_BEZEL_COLOR = "#0a0a0a";

	public static inline final DEFAULT_OS_ORIGINAL_MENU_SPLIT = 0.54;

	/** Reference seed metadata. **/
	public static function initialMetadata():SongMetadata {
		return {
			title: "Chamakay",
			artist: "Blood Orange",
			album: "Cupid Deluxe",
			artwork: "/default-artwork.png",
			duration: 252,
			currentTime: 47,
			rating: 4,
			trackNumber: 2,
			totalTracks: 12,
		};
	}

	public static function emptySavedColors():SavedColorHistory {
		return {
			case_: [],
			bg: [],
			ring: [],
			center: []
		};
	}

	/** Fresh default model — the reference `createInitialIpodWorkbenchModel`.
		Presentation colours come from the default preset (Presets owns the
		finish data). **/
	public static function createInitial():WorkbenchModel {
		final preset = Presets.get(Presets.DEFAULT_ID);
		final meta = initialMetadata();
		return {
			metadata: meta,
			playback: {
				currentTime: meta.currentTime,
				duration: meta.duration,
				selectionKind: Moment,
				rangeStartTime: null,
				rangeEndTime: null,
			},
			presentation: {
				skinColor: preset.defaultShellColor,
				bgColor: preset.defaultBackdropColor,
				ringColor: preset.defaultRingColor,
				centerColor: preset.defaultCenterColor,
				backColor: DEFAULT_BACK_COLOR,
				edgeColor: DEFAULT_BACK_COLOR,
				bezelColor: DEFAULT_BEZEL_COLOR,
				viewMode: Flat,
				hardwarePreset: Presets.DEFAULT_ID,
			},
			interaction: {
				interactionModel: Direct,
				osScreen: NowPlaying,
				menuIndex: 0,
				osOriginalMenuSplit: DEFAULT_OS_ORIGINAL_MENU_SPLIT,
				isNowPlayingEditable: false,
				isPlaying: false,
				batteryLevel: 1.0,
				batteryMode: Manual,
			},
			savedColors: emptySavedColors(),
		};
	}
}
