package core;

import utest.Assert;
import utest.Test;
import core.ipod.Wheel;

/** Phase 4: wheel quantizer — 15° threshold and ±180° seam (spec: click-wheel). **/
class WheelTest extends Test {
	function testSubThresholdIsInert() {
		// 14° clockwise → no tick.
		Assert.equals(0, Wheel.quantize(0, 14).tick);
	}

	function testAboveThresholdTicks() {
		Assert.equals(1, Wheel.quantize(0, 16).tick);
		Assert.equals(-1, Wheel.quantize(0, -16).tick);
	}

	function testExactlyThresholdIsInert() {
		// Strictly greater than 15° required.
		Assert.equals(0, Wheel.quantize(0, 15).tick);
	}

	function testSeamCrossingIsSmallDelta() {
		// +179° → −179° is a +2° move, not −358°.
		Assert.floatEquals(2.0, Wheel.normalizeDelta(-179 - 179));
		Assert.equals(0, Wheel.quantize(179, -179).tick);
	}

	function testAnchorResetsOnTick() {
		Assert.floatEquals(20.0, Wheel.quantize(0, 20).anchor);
	}

	function testAnchorHoldsBelowThreshold() {
		Assert.floatEquals(0.0, Wheel.quantize(0, 10).anchor);
	}

	function testAngleOfCardinalPoints() {
		// Pointer directly right of centre → 0°; directly below → +90°.
		Assert.floatEquals(0.0, Wheel.angleOf(0, 0, 10, 0));
		Assert.floatEquals(90.0, Wheel.angleOf(0, 0, 0, 10));
	}
}
