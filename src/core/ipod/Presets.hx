package core.ipod;

import core.ipod.Geometry;

/** Hardware revision identity. String-backed for snapshot parity. **/
enum abstract HardwarePresetId(String) to String {
	var Classic2007 = "classic-2007";
	var Classic2008 = "classic-2008";
	var Classic2009 = "classic-2009";
	var Classic2008Black = "classic-2008-black";
	var Classic2008Silver = "classic-2008-silver";

	public static function ofString(s:String):HardwarePresetId {
		return switch (s) {
			case "classic-2007": Classic2007;
			case "classic-2008": Classic2008;
			case "classic-2009": Classic2009;
			case "classic-2008-silver": Classic2008Silver;
			case _: Classic2008Black;
		}
	}
}

/** Screen content tokens — software layout, hand-tuned per preset (ported
	verbatim from `IPOD_CLASSIC_PRESETS[].screen`). **/
typedef ScreenTokens = {
	statusBarHeight:Int,
	statusBarPaddingX:Int,
	contentHeight:Int,
	contentPaddingX:Int,
	contentPaddingTop:Int,
	contentGapX:Int,
	artworkSize:Int,
	artworkColumnWidth:Int,
	progressHeight:Int,
	progressBottom:Int,
	progressPaddingX:Int,
	progressPaddingTop:Int,
	titleFontSize:Float,
	artistFontSize:Float,
	albumFontSize:Float,
	metaFontSize:Float,
	titleMarginBottom:Int,
	artistMarginBottom:Int,
	albumMarginBottom:Int,
	metaMarginBottom:Int,
};

/** Wheel content tokens (label + glyph sizing). **/
typedef WheelTokens = {
	labelFontSize:Float,
	labelTracking:String,
	sideIconSize:Int,
	playPauseIconSize:Int,
};

/**
	Per-preset finish + identity + content data, ported from the reference
	`IPOD_CLASSIC_PRESETS` (`/data/v0-ipod/packages/lib/ipod-classic-presets.ts`).

	`defaultRingColor` / `defaultCenterColor` are the reference's curated wheel
	overrides — only the black 2008 hand-tunes them; the others are "" meaning
	"derive from the case" (Color.deriveWheelColors). Face geometry is projected
	from `shellHeightPx` via `Geometry.machined`; `screen`/`wheel` carry the
	hand-tuned software tokens.
**/
typedef PresetDefinition = {
	id:HardwarePresetId,
	label:String,
	shortLabel:String,
	yearLabel:String,
	capacityLabel:String,
	shellHeightPx:Int,
	defaultShellColor:String,
	defaultBackdropColor:String,
	defaultRingColor:String,
	defaultCenterColor:String,
	labelTracking:String,
	screen:ScreenTokens,
	wheel:WheelTokens,
};

class Presets {
	public static inline final DEFAULT_ID = HardwarePresetId.Classic2008Black;

	/** The 580 px face's shared screen tokens (2007/2008/black/silver). **/
	static function screen580():ScreenTokens {
		return {
			statusBarHeight: 18,
			statusBarPaddingX: 8,
			contentHeight: 138,
			contentPaddingX: 12,
			contentPaddingTop: 10,
			contentGapX: 12,
			artworkSize: 132,
			artworkColumnWidth: 144,
			progressHeight: 34,
			progressBottom: 4,
			progressPaddingX: 12,
			progressPaddingTop: 4,
			titleFontSize: 14.5,
			artistFontSize: 11.2,
			albumFontSize: 11.2,
			metaFontSize: 10.5,
			titleMarginBottom: 4,
			artistMarginBottom: 4,
			albumMarginBottom: 10,
			metaMarginBottom: 6,
		};
	}

	static function screen620():ScreenTokens {
		return {
			statusBarHeight: 17,
			statusBarPaddingX: 8,
			contentHeight: 134,
			contentPaddingX: 9,
			contentPaddingTop: 8,
			contentGapX: 8,
			artworkSize: 126,
			artworkColumnWidth: 136,
			progressHeight: 31,
			progressBottom: 2,
			progressPaddingX: 8,
			progressPaddingTop: 3,
			titleFontSize: 14.0,
			artistFontSize: 11.0,
			albumFontSize: 11.0,
			metaFontSize: 10.0,
			titleMarginBottom: 4,
			artistMarginBottom: 4,
			albumMarginBottom: 9,
			metaMarginBottom: 5,
		};
	}

	static function wheelTokens(labelFontSize:Float, tracking:String, side:Int, play:Int):WheelTokens {
		return {
			labelFontSize: labelFontSize,
			labelTracking: tracking,
			sideIconSize: side,
			playPauseIconSize: play
		};
	}

	static var ALL:Array<PresetDefinition> = [
		{
			id: Classic2007,
			label: "Classic 2007 · 6th Gen",
			shortLabel: "2007",
			yearLabel: "2007",
			capacityLabel: "160GB",
			shellHeightPx: 580,
			defaultShellColor: "#F2F2F2",
			defaultBackdropColor: "#FFFFFF",
			defaultRingColor: "",
			defaultCenterColor: "",
			labelTracking: "0.18em",
			screen: screen580(),
			wheel: wheelTokens(11.2, "0.18em", 22, 18),
		},
		{
			id: Classic2008,
			label: "Classic 2008 · 6.5 Gen",
			shortLabel: "2008",
			yearLabel: "2008",
			capacityLabel: "120GB",
			shellHeightPx: 580,
			defaultShellColor: "#E8E8E8",
			defaultBackdropColor: "#FFFFFF",
			defaultRingColor: "",
			defaultCenterColor: "",
			labelTracking: "0.08em",
			screen: screen580(),
			wheel: wheelTokens(11.5, "0.08em", 20, 15),
		},
		{
			id: Classic2008Black,
			label: "Classic 2008 · Black",
			shortLabel: "2008 Black",
			yearLabel: "2008",
			capacityLabel: "120GB",
			shellHeightPx: 580,
			defaultShellColor: "#1b1818",
			defaultBackdropColor: "#0048FF",
			defaultRingColor: "#313030",
			defaultCenterColor: "#141212",
			labelTracking: "0.08em",
			screen: screen580(),
			wheel: wheelTokens(11.5, "0.08em", 20, 15),
		},
		{
			id: Classic2008Silver,
			label: "Classic 2008 · Silver",
			shortLabel: "2008 Silver",
			yearLabel: "2008",
			capacityLabel: "120GB",
			shellHeightPx: 580,
			defaultShellColor: "#E8E8E8",
			defaultBackdropColor: "#FFFFFF",
			defaultRingColor: "",
			defaultCenterColor: "",
			labelTracking: "0.08em",
			screen: screen580(),
			wheel: wheelTokens(11.5, "0.08em", 20, 15),
		},
		{
			id: Classic2009,
			label: "Classic 2009 · Late 160GB",
			shortLabel: "2009",
			yearLabel: "2009",
			capacityLabel: "160GB",
			shellHeightPx: 620,
			defaultShellColor: "#F7F7F7",
			defaultBackdropColor: "#FFFFFF",
			defaultRingColor: "",
			defaultCenterColor: "",
			labelTracking: "0.16em",
			screen: screen620(),
			wheel: wheelTokens(10.9, "0.16em", 18, 14),
		},
	];

	public static function all():Array<PresetDefinition> {
		return ALL;
	}

	/** Lookup by id, falling back to the default preset (reference parity). **/
	public static function get(id:HardwarePresetId):PresetDefinition {
		for (p in ALL) {
			if (p.id == id) {
				return p;
			}
		}
		return get(DEFAULT_ID);
	}

	/** Machined face geometry for a preset, projected at its shell height. **/
	public static function machined(id:HardwarePresetId):Geometry.MachinedGeometry {
		return Geometry.machined(get(id).shellHeightPx);
	}
}
