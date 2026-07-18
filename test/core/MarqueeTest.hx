package core;

import utest.Assert;
import utest.Test;
import core.ipod.Marquee;

/** Phase 4: marquee timeline math (spec: ipod-os marquee). **/
class MarqueeTest extends Test {
	static final FITS:MarqueeMetrics = {containerWidth: 200, contentWidth: 120};
	static final OVERFLOWS:MarqueeMetrics = {containerWidth: 120, contentWidth: 300};

	function testNonOverflowStaysStatic() {
		final f = Marquee.frame(FITS, 3200);
		Assert.isFalse(f.overflow);
		Assert.floatEquals(0.0, f.translateX);
		Assert.floatEquals(0.0, f.cycleDurationMs);
	}

	function testOverflowDetection() {
		Assert.isTrue(Marquee.hasOverflow(OVERFLOWS));
		Assert.isFalse(Marquee.hasOverflow(FITS));
	}

	function testDeterministicTimeline() {
		// Same inputs → identical offsets.
		final a = Marquee.frame(OVERFLOWS, 3200);
		final b = Marquee.frame(OVERFLOWS, 3200);
		Assert.floatEquals(a.translateX, b.translateX);
	}

	function testLoopScrollDistanceIsContentPlusGap() {
		// content 300 + 80 gap.
		Assert.floatEquals(380.0, Marquee.scrollDistance(OVERFLOWS, Loop));
	}

	function testResetScrollDistanceIsOverflowOnly() {
		// 300 − 120.
		Assert.floatEquals(180.0, Marquee.scrollDistance(OVERFLOWS, Reset));
	}

	function testStaysStillDuringStartDelay() {
		// Within the 2500 ms initial pause, offset is 0.
		Assert.floatEquals(0.0, Marquee.frame(OVERFLOWS, 1000).translateX);
	}

	function testScrollsAfterDelay() {
		// Just past the delay, it has begun crawling left (negative).
		final f = Marquee.frame(OVERFLOWS, 3000);
		Assert.isTrue(f.translateX < 0);
	}

	function testStaggerDelaysSecondLine() {
		// A staggered line at the same wall-clock time is earlier in its cycle,
		// so still within the start pause while line 0 has begun.
		final line0 = Marquee.frame(OVERFLOWS, 3000, 0);
		final line1 = Marquee.frame(OVERFLOWS, 3000, 1); // 600 ms behind → still paused
		Assert.isTrue(line0.translateX < 0);
		Assert.floatEquals(0.0, line1.translateX);
	}
}
