package core.ipod;

typedef Rgb = {r:Float, g:Float, b:Float};
typedef Hsl = {h:Float, s:Float, l:Float};
typedef Lab = {l:Float, a:Float, b:Float};

/** A wheel colorway: three-stop gradients for ring + centre, plus borders. **/
typedef WheelColors = {
	gradientFrom:String,
	gradientVia:String,
	gradientTo:String,
	border:String,
	labelColor:String,
	centerBorder:String,
	centerFrom:String,
	centerVia:String,
	centerTo:String,
};

/** One OKLCH undertone family for the grey system. **/
typedef GreyFamily = {
	id:String,
	label:String,
	hue:Float,
	chroma:Float,
};

/** A generated grey swatch. **/
typedef GreySwatch = {
	label:String,
	hex:String,
	lightness:Float,
};

/** An authentic Apple finish (case colour). **/
typedef Finish = {
	id:String,
	label:String,
	generation:String,
	year:Int,
	hex:String,
	wheelVariant:String,
};

/**
	Colour math ported from the reference (`color-proximity.ts`,
	`color-manifest.ts`) plus a canonical OKLCH→sRGB path (Björn Ottosson's
	OKLab) standing in for the reference's browser-`oklch()` dependency, so the
	138-tone grey system is generated purely in core and compiles everywhere.

	All pure functions — zero platform imports.
**/
class Color {
	// ── hex ⇄ rgb ────────────────────────────────────────────────────
	static inline function clamp255(x:Float):Int {
		final r = Math.round(x);
		return r < 0 ? 0 : (r > 255 ? 255 : r);
	}

	static inline function hexDigit(c:Int):Int {
		// '0'..'9' -> 0..9, 'a'..'f'/'A'..'F' -> 10..15, else 0.
		return if (c >= 48 && c <= 57) c - 48; else if (c >= 97 && c <= 102) c - 87; else if (c >= 65 && c <= 70) c - 55; else 0;
	}

	static function pair(hex:String, i:Int):Int {
		return hexDigit(hex.charCodeAt(i)) * 16 + hexDigit(hex.charCodeAt(i + 1));
	}

	/** Parse `#rgb` or `#rrggbb` (case-insensitive). Invalid → black. **/
	public static function hexToRgb(hex:String):Rgb {
		if (!validateHex(hex)) {
			return {r: 0, g: 0, b: 0};
		}
		var body = hex.charAt(0) == "#" ? hex.substr(1) : hex;
		if (body.length == 3) {
			body = body.charAt(0) + body.charAt(0) + body.charAt(1) + body.charAt(1) + body.charAt(2) + body.charAt(2);
		}
		return {r: pair(body, 0), g: pair(body, 2), b: pair(body, 4)};
	}

	static inline function toHex2(x:Int):String {
		final s = StringTools.hex(x);
		return (s.length < 2 ? "0" + s : s).toLowerCase();
	}

	/** Reference `rgbToHex` — clamps, rounds, uppercases. **/
	public static function rgbToHex(r:Float, g:Float, b:Float):String {
		return ("#" + toHex2(clamp255(r)) + toHex2(clamp255(g)) + toHex2(clamp255(b))).toUpperCase();
	}

	// ── hsl (port of color-proximity) ────────────────────────────────

	public static function hexToHsl(hex:String):Hsl {
		final rgb = hexToRgb(hex);
		final nr = rgb.r / 255;
		final ng = rgb.g / 255;
		final nb = rgb.b / 255;
		final max = Math.max(nr, Math.max(ng, nb));
		final min = Math.min(nr, Math.min(ng, nb));
		final l = (max + min) / 2;
		var h = 0.0;
		var s = 0.0;
		if (max != min) {
			final d = max - min;
			s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
			if (max == nr) {
				h = ((ng - nb) / d + (ng < nb ? 6 : 0)) / 6;
			} else if (max == ng) {
				h = ((nb - nr) / d + 2) / 6;
			} else {
				h = ((nr - ng) / d + 4) / 6;
			}
		}
		return {h: Math.round(h * 360), s: s, l: l};
	}

	public static function hslToHex(h:Float, s:Float, l:Float):String {
		final hue = ((h % 360) + 360) % 360;
		final c = (1 - Math.abs(2 * l - 1)) * s;
		final x = c * (1 - Math.abs(((hue / 60) % 2) - 1));
		final m = l - c / 2;
		final hPrime = hue / 60;
		var r = 0.0;
		var g = 0.0;
		var b = 0.0;
		if (hPrime < 1) {
			r = c;
			g = x;
		} else if (hPrime < 2) {
			r = x;
			g = c;
		} else if (hPrime < 3) {
			g = c;
			b = x;
		} else if (hPrime < 4) {
			g = x;
			b = c;
		} else if (hPrime < 5) {
			r = x;
			b = c;
		} else {
			r = c;
			b = x;
		}
		return rgbToHex((r + m) * 255, (g + m) * 255, (b + m) * 255);
	}

	// ── CIE Lab + CIEDE2000 (port of color-proximity) ────────────────

	static function rgbToXyz(rgb:Rgb):{x:Float, y:Float, z:Float} {
		final lin = (c:Float) -> {
			final n = c / 255;
			return n > 0.04045 ? Math.pow((n + 0.055) / 1.055, 2.4) : n / 12.92;
		};
		final nr = lin(rgb.r);
		final ng = lin(rgb.g);
		final nb = lin(rgb.b);
		return {
			x: (nr * 0.4124564 + ng * 0.3575761 + nb * 0.1804375) * 100,
			y: (nr * 0.2126729 + ng * 0.7151522 + nb * 0.072175) * 100,
			z: (nr * 0.0193339 + ng * 0.119192 + nb * 0.9503041) * 100,
		};
	}

	static function xyzToLab(xyz:{x:Float, y:Float, z:Float}):Lab {
		final f = (t:Float) -> t > 0.008856 ? Math.pow(t, 1 / 3) : 7.787 * t + 16 / 116;
		final x = f(xyz.x / 95.047);
		final y = f(xyz.y / 100);
		final z = f(xyz.z / 108.883);
		return {l: 116 * y - 16, a: 500 * (x - y), b: 200 * (y - z)};
	}

	public static function hexToLab(hex:String):Lab {
		return xyzToLab(rgbToXyz(hexToRgb(hex)));
	}

	public static function deltaECIE76(a:String, b:String):Float {
		final la = hexToLab(a);
		final lb = hexToLab(b);
		final dl = la.l - lb.l;
		final da = la.a - lb.a;
		final db = la.b - lb.b;
		return Math.sqrt(dl * dl + da * da + db * db);
	}

	static inline function deg(rad:Float):Float {
		return rad * 180 / Math.PI;
	}

	static inline function rad(d:Float):Float {
		return d * Math.PI / 180;
	}

	/** CIEDE2000 colour difference — the reference's `deltaECIEDE2000`. **/
	public static function deltaECIEDE2000(a:String, b:String):Float {
		final la = hexToLab(a);
		final lb = hexToLab(b);
		final l1 = la.l;
		final a1 = la.a;
		final b1 = la.b;
		final l2 = lb.l;
		final a2 = lb.a;
		final b2 = lb.b;

		final c1 = Math.sqrt(a1 * a1 + b1 * b1);
		final c2 = Math.sqrt(a2 * a2 + b2 * b2);
		final cBar = (c1 + c2) / 2;
		final cBar7 = Math.pow(cBar, 7);
		final g = 0.5 * (1 - Math.sqrt(cBar7 / (cBar7 + Math.pow(25, 7))));
		final a1p = a1 * (1 + g);
		final a2p = a2 * (1 + g);
		final c1p = Math.sqrt(a1p * a1p + b1 * b1);
		final c2p = Math.sqrt(a2p * a2p + b2 * b2);
		final cBarPrime = (c1p + c2p) / 2;

		var h1p = deg(Math.atan2(b1, a1p));
		if (h1p < 0) {
			h1p += 360;
		}
		var h2p = deg(Math.atan2(b2, a2p));
		if (h2p < 0) {
			h2p += 360;
		}

		final deltaLp = l2 - l1;
		final deltaCp = c2p - c1p;

		var deltaHp = 0.0;
		if (c1p * c2p != 0) {
			var dh = h2p - h1p;
			if (Math.abs(dh) > 180) {
				dh = dh > 0 ? dh - 360 : dh + 360;
			}
			deltaHp = 2 * Math.sqrt(c1p * c2p) * Math.sin(rad(dh) / 2);
		}

		final lBarPrime = (l1 + l2) / 2;
		final hBarPrime = Math.abs(h1p - h2p) > 180 ? (h1p + h2p + 360) / 2 : (h1p + h2p) / 2;

		final t = 1 - 0.17 * Math.cos(rad(hBarPrime - 30)) + 0.24 * Math.cos(rad(2 * hBarPrime)) + 0.32 * Math.cos(rad(3 * hBarPrime + 6))
			- 0.2 * Math.cos(rad(4 * hBarPrime - 63));

		final sl = 1 + (0.015 * Math.pow(lBarPrime - 50, 2)) / Math.sqrt(20 + Math.pow(lBarPrime - 50, 2));
		final sc = 1 + 0.045 * cBarPrime;
		final sh = 1 + 0.015 * cBarPrime * t;

		final cBarPrime7 = Math.pow(cBarPrime, 7);
		final rt = -2 * Math.sqrt(cBarPrime7 / (cBarPrime7 + Math.pow(25, 7))) * Math.sin(rad(60 * Math.exp(-Math.pow((hBarPrime - 275) / 25, 2))));

		return Math.sqrt(Math.pow(deltaLp / sl, 2) + Math.pow(deltaCp / sc, 2) + Math.pow(deltaHp / sh, 2) + rt * (deltaCp / sc) * (deltaHp / sh));
	}

	public static inline function colorDistance(a:String, b:String):Float {
		return deltaECIEDE2000(a, b);
	}

	// ── hex validation (spec: theming) ───────────────────────────────

	/** Matches the spec regex `^#(?:[0-9a-f]{3}){1,2}$` (case-insensitive):
		exactly `#rgb` or `#rrggbb`. **/
	public static function validateHex(hex:String):Bool {
		final re = ~/^#([0-9a-f]{3}|[0-9a-f]{6})$/i;
		return re.match(hex);
	}

	// ── gasket derivation (port of deriveGasketColor) ────────────────

	public static function deriveGasketColor(skinHex:String):String {
		final hsl = hexToHsl(skinHex);
		if (hsl.l < 0.18) {
			return "#110f0f";
		}
		if (hsl.l > 0.7) {
			return hslToHex(hsl.h, hsl.s, hsl.l);
		}
		final ratio = 0.55 + (hsl.l - 0.18) * 0.63;
		final gasketL = Math.max(0.06, hsl.l * ratio);
		return hslToHex(hsl.h, hsl.s * 0.5, gasketL);
	}

	// ── wheel colour derivation (port of deriveWheelColors) ──────────

	public static function deriveWheelColors(caseHex:String):WheelColors {
		final hsl = hexToHsl(caseHex);
		final h = hsl.h;
		final s = hsl.s;
		final caseL = hsl.l;

		var wheelMidL:Float;
		if (caseL < 0.1) {
			wheelMidL = caseL + 0.055;
		} else if (caseL < 0.3) {
			wheelMidL = caseL + 0.035;
		} else if (caseL < 0.5) {
			wheelMidL = caseL - 0.02;
		} else if (caseL < 0.75) {
			wheelMidL = caseL - 0.07;
		} else {
			wheelMidL = caseL - 0.1;
		}

		final wheelTopL = Math.min(wheelMidL + 0.025, 1);
		final wheelBottomL = Math.max(wheelMidL - 0.035, 0);
		final borderL = Math.max(wheelTopL - 0.015, 0.02);
		final centerMidL = Math.max(wheelMidL - 0.06, 0.015);
		final centerTopL = Math.min(centerMidL + 0.02, 1);
		final centerBottomL = Math.max(centerMidL - 0.03, 0);
		final centerBorderL = Math.min(centerTopL + 0.01, 1);
		final labelColor = wheelMidL < 0.38 ? "#FFFFFF" : (wheelMidL < 0.6 ? "#B0B0B0" : "#787880");

		return {
			gradientFrom: hslToHex(h, s, wheelTopL),
			gradientVia: hslToHex(h, s, wheelMidL),
			gradientTo: hslToHex(h, s, wheelBottomL),
			border: hslToHex(h, s * 0.7, borderL),
			labelColor: labelColor,
			centerBorder: hslToHex(h, s * 0.7, centerBorderL),
			centerFrom: hslToHex(h, s, centerTopL),
			centerVia: hslToHex(h, s, centerMidL),
			centerTo: hslToHex(h, s, centerBottomL),
		};
	}

	// ── OKLCH → sRGB (Björn Ottosson OKLab) ──────────────────────────

	static inline function gamma(x:Float):Float {
		return x >= 0.0031308 ? 1.055 * Math.pow(x, 1 / 2.4) - 0.055 : 12.92 * x;
	}

	/** Convert an OKLCH triple (l∈[0,1], chroma, hue°) to an sRGB hex.
		Out-of-gamut channels are clamped by `rgbToHex`. **/
	public static function oklchToHex(l:Float, c:Float, hueDeg:Float):String {
		final hr = rad(hueDeg);
		final aa = c * Math.cos(hr);
		final bb = c * Math.sin(hr);

		// OKLab -> LMS' (cube of l'ms)
		final l_ = l + 0.3963377774 * aa + 0.2158037573 * bb;
		final m_ = l - 0.1055613458 * aa - 0.0638541728 * bb;
		final s_ = l - 0.0894841775 * aa - 1.2914855480 * bb;
		final lC = l_ * l_ * l_;
		final mC = m_ * m_ * m_;
		final sC = s_ * s_ * s_;

		// LMS -> linear sRGB
		final rLin = 4.0767416621 * lC - 3.3077115913 * mC + 0.2309699292 * sC;
		final gLin = -1.2684380046 * lC + 2.6097574011 * mC - 0.3413193965 * sC;
		final bLin = -0.0041960863 * lC - 0.7034186147 * mC + 1.7076147010 * sC;

		return rgbToHex(gamma(rLin) * 255, gamma(gLin) * 255, gamma(bLin) * 255);
	}

	// ── grey system (6 families × 23 stops = 138 tones) ──────────────

	/** OKLCH undertone families, ported from `color-manifest.json`. **/
	public static final GREY_FAMILIES:Array<GreyFamily> = [
		{
			id: "neutral",
			label: "Neutral",
			hue: 0,
			chroma: 0
		},
		{
			id: "warm",
			label: "Warm",
			hue: 85,
			chroma: 0.008
		},
		{
			id: "cool",
			label: "Cool",
			hue: 260,
			chroma: 0.008
		},
		{
			id: "greige",
			label: "Greige",
			hue: 100,
			chroma: 0.006
		},
		{
			id: "sage",
			label: "Sage",
			hue: 135,
			chroma: 0.01
		},
		{
			id: "lavender",
			label: "Lavender",
			hue: 290,
			chroma: 0.012
		},
	];

	/** 23 perceptually-spaced lightness stops (denser in the mid-range). **/
	public static final GREY_LIGHTNESS_STOPS:Array<Float> = [
		1.0, 0.975, 0.95, 0.925, 0.9, 0.88, 0.84, 0.8, 0.76, 0.72, 0.68, 0.63, 0.58, 0.53, 0.48, 0.42, 0.37, 0.32, 0.27, 0.22, 0.15, 0.08, 0.0,
	];

	/**
		Build one family's ramp: the 23 lightness stops rendered at the family's
		OKLCH hue/chroma (chroma 0 → pure sRGB grey). Every family yields all 23
		stops, so the system is exactly 6 × 23 = 138 tones (theming spec) — this
		diverges deliberately from the reference `buildGreyRamp`, which skipped
		L=0/L=1 and de-duped for non-neutral families.
	**/
	public static function buildGreyRamp(family:GreyFamily):Array<GreySwatch> {
		final out:Array<GreySwatch> = [];
		for (l in GREY_LIGHTNESS_STOPS) {
			var hex:String;
			if (family.chroma > 0) {
				hex = oklchToHex(l, family.chroma, family.hue);
			} else {
				final v = clamp255(l * 255);
				hex = ("#" + toHex2(v) + toHex2(v) + toHex2(v)).toUpperCase();
			}
			out.push({label: family.label + " " + Math.round(l * 100), hex: hex, lightness: l});
		}
		return out;
	}

	/** The full 138-tone system: every family's ramp, in family order. **/
	public static function buildGreySystem():Array<GreySwatch> {
		final out:Array<GreySwatch> = [];
		for (family in GREY_FAMILIES) {
			for (swatch in buildGreyRamp(family)) {
				out.push(swatch);
			}
		}
		return out;
	}

	/** Pure achromatic grey at a lightness stop — the "undertone" reference a
		tinted family stop is measured against. **/
	public static function pureGrey(l:Float):String {
		final v = clamp255(l * 255);
		return ("#" + toHex2(v) + toHex2(v) + toHex2(v)).toUpperCase();
	}

	// ── authentic Apple finishes (port of color-manifest.json) ───────
	public static final APPLE_FINISHES:Array<Finish> = [
		{
			id: "white-1g",
			label: "White",
			generation: "1st–3rd Gen",
			year: 2001,
			hex: "#FFFFFF",
			wheelVariant: "light"
		},
		{
			id: "white-4g",
			label: "White",
			generation: "4th Gen (Click Wheel)",
			year: 2004,
			hex: "#F7F7F7",
			wheelVariant: "light"
		},
		{
			id: "white-5g",
			label: "White",
			generation: "5th Gen (Video)",
			year: 2005,
			hex: "#F5F5F0",
			wheelVariant: "light"
		},
		{
			id: "black-5g",
			label: "Black",
			generation: "5th Gen (Video)",
			year: 2005,
			hex: "#1b1818",
			wheelVariant: "dark"
		},
		{
			id: "silver-6g",
			label: "Silver",
			generation: "Classic 6th Gen",
			year: 2007,
			hex: "#C0C0C0",
			wheelVariant: "light"
		},
		{
			id: "black-6g",
			label: "Black",
			generation: "Classic 6th Gen",
			year: 2007,
			hex: "#1c1a1b",
			wheelVariant: "dark"
		},
		{
			id: "charcoal-7g",
			label: "Charcoal",
			generation: "Classic 7th Gen",
			year: 2008,
			hex: "#2D2F34",
			wheelVariant: "dark"
		},
		{
			id: "black-7g",
			label: "Black",
			generation: "Classic 7th Gen",
			year: 2009,
			hex: "#1A1B1F",
			wheelVariant: "dark"
		},
		{
			id: "u2-special",
			label: "U2 Special Edition",
			generation: "U2 Edition",
			year: 2004,
			hex: "#111111",
			wheelVariant: "dark"
		},
		{
			id: "product-red",
			label: "(PRODUCT)RED",
			generation: "Special Edition",
			year: 2006,
			hex: "#CC0000",
			wheelVariant: "dark"
		},
	];
}
