package core;

import utest.Assert;
import utest.Test;
import core.ipod.Geometry;
import core.ipod.Presets;

/** Phase 3: machinedGeometry goldens pinned to the reference mm→px projection.
	Values verified against `machinedGeometry(580)` in
	`/data/v0-ipod/packages/lib/ipod-classic-presets.ts`. **/
class GeometryTest extends Test {
	function testMachined580ShellAndScreenAndWheel() {
		final g = Geometry.machined(580);
		// Shell outline.
		Assert.floatEquals(346.3, g.shell.width);
		Assert.floatEquals(580, g.shell.height);
		Assert.floatEquals(35.9, g.shell.radius);
		Assert.floatEquals(34.9, g.shell.innerRadius);
		Assert.floatEquals(27.5, g.shell.paddingX);
		Assert.floatEquals(27.7, g.shell.paddingTop);
		Assert.floatEquals(63.9, g.shell.paddingBottom);
		Assert.floatEquals(54.1, g.shell.controlMarginTop);
		// Screen aperture (LCD content frame).
		Assert.floatEquals(291.4, g.screen.frameWidth);
		Assert.floatEquals(221.4, g.screen.frameHeight);
		Assert.floatEquals(16.8, g.screen.outerRadius);
		Assert.floatEquals(16.8, g.screen.innerRadius);
		// Wheel + centre button.
		Assert.floatEquals(212.9, g.wheel.size);
		Assert.floatEquals(76.8, g.wheel.centerSize);
	}

	function testSpecToleranceValues() {
		// Spec device-geometry: each within 0.5 px of the stated reference.
		final g = Geometry.machined(580);
		Assert.isTrue(Math.abs(g.shell.width - 346) < 0.5);
		Assert.isTrue(Math.abs(g.wheel.size - 212.9) < 0.5);
		Assert.isTrue(Math.abs(g.wheel.centerSize - 76.8) < 0.5);
		Assert.isTrue(Math.abs(g.screen.frameWidth - 291) < 0.5);
		Assert.isTrue(Math.abs(g.screen.frameHeight - 221) < 0.5);
	}

	function testWheelLabelSeatIsHalfBand() {
		final g = Geometry.machined(580);
		final seat = Geometry.wheelLabelSeatPx(g.wheel);
		// (212.9 - 76.8) / 2 * 0.5 = 34.025 -> 34.0
		Assert.floatEquals(34.0, seat);
	}

	function testMachined620Scales() {
		final g = Geometry.machined(620);
		// px = mm * 620 / 103.5
		Assert.floatEquals(370.2, g.shell.width);
		Assert.floatEquals(227.6, g.wheel.size);
		Assert.floatEquals(620, g.shell.height);
	}

	// ── presets (spec: device-geometry) ──────────────────────────────

	function testDefaultPresetIs580Black() {
		final p = Presets.get(Presets.DEFAULT_ID);
		Assert.equals("classic-2008-black", (p.id : String));
		Assert.equals(580, p.shellHeightPx);
		Assert.floatEquals(580, Presets.machined(p.id).shell.height);
	}

	function testPreset2009RendersAt620() {
		Assert.floatEquals(620, Presets.machined(Classic2009).shell.height);
		Assert.equals("0.16em", Presets.get(Classic2009).labelTracking);
	}

	function testFivePresets() {
		Assert.equals(5, Presets.all().length);
	}
}
