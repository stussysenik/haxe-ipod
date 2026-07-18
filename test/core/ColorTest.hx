package core;

import utest.Assert;
import utest.Test;
import core.ipod.Color;

/** Phase 3: colour math ports + OKLCH grey system, pinned to reference values. **/
class ColorTest extends Test {
	// ── hex ⇄ rgb ────────────────────────────────────────────────────
	function testHexToRgb() {
		final rgb = Color.hexToRgb("#1b1818");
		Assert.equals(27.0, rgb.r);
		Assert.equals(24.0, rgb.g);
		Assert.equals(24.0, rgb.b);
	}

	function testShorthandHex() {
		final rgb = Color.hexToRgb("#fff");
		Assert.equals(255.0, rgb.r);
		Assert.equals(255.0, rgb.g);
		Assert.equals(255.0, rgb.b);
	}

	function testRgbToHexRoundsClampsUppercases() {
		Assert.equals("#1B1818", Color.rgbToHex(27, 24, 24));
		Assert.equals("#FFFFFF", Color.rgbToHex(300, 260, 255.4));
		Assert.equals("#000000", Color.rgbToHex(-5, 0, 0));
	}

	// ── hex validation (spec: theming) ───────────────────────────────

	function testValidateHexRejectsFiveDigits() {
		Assert.isFalse(Color.validateHex("#12345")); // spec scenario
	}

	function testValidateHexAcceptsThreeAndSix() {
		Assert.isTrue(Color.validateHex("#fff"));
		Assert.isTrue(Color.validateHex("#1b1818"));
		Assert.isTrue(Color.validateHex("#ABCDEF"));
	}

	function testValidateHexRejectsMalformed() {
		Assert.isFalse(Color.validateHex("1b1818")); // no hash
		Assert.isFalse(Color.validateHex("#GG0000")); // non-hex
		Assert.isFalse(Color.validateHex("#12")); // too short
		Assert.isFalse(Color.validateHex("")); // empty
	}

	// ── CIEDE2000 ─────────────────────────────────────────────────────

	function testDeltaEIdentityIsZero() {
		Assert.floatEquals(0.0, Color.deltaECIEDE2000("#1b1818", "#1b1818"));
	}

	function testDeltaEWhiteBlackIsLarge() {
		// Perceptual black↔white distance is ~100 in CIEDE2000.
		Assert.isTrue(Color.deltaECIEDE2000("#000000", "#FFFFFF") > 95);
	}

	// ── gasket derivation ─────────────────────────────────────────────

	function testGasketDarkCaseFixed() {
		// #1b1818 has L < 0.18 → the reference's fixed near-black literal (lowercase).
		Assert.equals("#110f0f", Color.deriveGasketColor("#1b1818"));
	}

	function testGasketDependsOnCase() {
		// A mid case yields a derived (non-fixed) gasket that differs from the dark one.
		Assert.notEquals("#110f0f", Color.deriveGasketColor("#888888"));
	}

	// ── wheel derivation ──────────────────────────────────────────────

	function testWheelLabelWhiteForDarkCase() {
		final w = Color.deriveWheelColors("#1b1818");
		Assert.equals("#FFFFFF", w.labelColor);
	}

	// ── OKLCH anchors ─────────────────────────────────────────────────

	function testOklchWhiteBlack() {
		Assert.equals("#FFFFFF", Color.oklchToHex(1, 0, 0));
		Assert.equals("#000000", Color.oklchToHex(0, 0, 0));
	}

	function testOklchRedAnchor() {
		// oklch(0.62796, 0.25768, 29.234) is sRGB red.
		final hex = Color.oklchToHex(0.62796, 0.25768, 29.234);
		Assert.isTrue(Color.deltaECIEDE2000(hex, "#FF0000") < 2.0);
	}

	// ── grey system (spec: theming) ──────────────────────────────────

	function testGreySystemIs138() {
		Assert.equals(138, Color.buildGreySystem().length);
		Assert.equals(6, Color.GREY_FAMILIES.length);
	}

	function testSageFamilyHas23MonotonicStops() {
		final sage = Color.GREY_FAMILIES.filter(f -> f.id == "sage")[0];
		final ramp = Color.buildGreyRamp(sage);
		Assert.equals(23, ramp.length);
		// Lightness strictly decreasing across the ramp.
		for (i in 1...ramp.length) {
			Assert.isTrue(ramp[i].lightness < ramp[i - 1].lightness);
		}
	}

	function testSageUndertoneWithinThreshold() {
		// Each stop within ΔE ≤ 15 of the pure grey at the same lightness
		// (the undertone is a subtle tint, not a hue shift).
		final sage = Color.GREY_FAMILIES.filter(f -> f.id == "sage")[0];
		for (swatch in Color.buildGreyRamp(sage)) {
			final d = Color.deltaECIEDE2000(swatch.hex, Color.pureGrey(swatch.lightness));
			Assert.isTrue(d <= 15, 'sage stop ${swatch.hex} deltaE $d exceeds 15');
		}
	}

	function testGreyRampExactGoldens() {
		// Regression pins for the OKLCH→sRGB path: subtle undertones at three
		// lightness stops. Drift in the colour math flips these.
		final ramp = (id:String) -> Color.buildGreyRamp(Color.GREY_FAMILIES.filter(f -> f.id == id)[0]);
		final sage = ramp("sage");
		Assert.equals("#DBE0D9", sage[4].hex); // L 0.90, green undertone
		Assert.equals("#5B5F59", sage[14].hex); // L 0.48
		Assert.equals("#191C17", sage[19].hex); // L 0.22
		final warm = ramp("warm");
		Assert.equals("#E0DED8", warm[4].hex); // yellow undertone
		final cool = ramp("cool");
		Assert.equals("#DBDEE3", cool[4].hex); // blue undertone
	}

	function testNeutralFamilyIsPureGrey() {
		final neutral = Color.GREY_FAMILIES.filter(f -> f.id == "neutral")[0];
		for (swatch in Color.buildGreyRamp(neutral)) {
			final rgb = Color.hexToRgb(swatch.hex);
			Assert.isTrue(rgb.r == rgb.g && rgb.g == rgb.b);
		}
	}

	// ── Apple finishes ────────────────────────────────────────────────

	function testFinishesCarryReferenceHexes() {
		final byId = new Map<String, String>();
		for (f in Color.APPLE_FINISHES) {
			byId.set(f.id, f.hex);
		}
		Assert.equals("#C0C0C0", byId.get("silver-6g"));
		Assert.equals("#1c1a1b", byId.get("black-6g"));
		Assert.equals("#2D2F34", byId.get("charcoal-7g"));
	}
}
