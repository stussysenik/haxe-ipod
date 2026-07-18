package core;

import utest.Assert;
import utest.Test;
import core.ipod.Battery;

/** Phase 4: solar battery drain (spec: ipod-os battery simulation). **/
class BatteryTest extends Test {
	function testNoDrainAtStart() {
		// Zero progress → level unchanged.
		Assert.floatEquals(1.0, Battery.solarLevel(1.0, 0, 252));
	}

	function testDrainsWithProgress() {
		// Full song from full charge: 1 − (1−0.08)·1·0.05 = 0.954.
		Assert.floatEquals(0.954, Battery.solarLevel(1.0, 252, 252));
	}

	function testFloorHolds() {
		// At the floor it stays; below it, it is lifted back to the floor.
		Assert.floatEquals(0.08, Battery.solarLevel(0.08, 252, 252));
		Assert.floatEquals(0.08, Battery.solarLevel(0.05, 252, 252));
	}

	function testNeverBelowFloor() {
		for (start in [1.0, 0.5, 0.1, 0.08]) {
			for (t in [0, 100, 252, 9999]) {
				Assert.isTrue(Battery.solarLevel(start, t, 252) >= Battery.FLOOR);
			}
		}
	}

	function testZeroDurationIsInert() {
		Assert.floatEquals(0.7, Battery.solarLevel(0.7, 100, 0));
	}

	function testPersistedClampRange() {
		Assert.floatEquals(1.0, Battery.clampPersisted(1.5));
		Assert.floatEquals(0.08, Battery.clampPersisted(0.0));
		Assert.floatEquals(0.5, Battery.clampPersisted(0.5));
	}
}
