package core;

import utest.Assert;
import utest.Test;
import core.ipod.Format;

/** Phase 5: timecode formatting (spec: ipod-os Now Playing progress readout). **/
class FormatTest extends Test {
	function testElapsed() {
		Assert.equals("0:47", Format.timecode(47)); // spec scenario
		Assert.equals("3:25", Format.timecode(205));
		Assert.equals("0:00", Format.timecode(0));
		Assert.equals("0:05", Format.timecode(5));
	}

	function testRemaining() {
		Assert.equals("-3:25", Format.remaining(47, 252)); // spec scenario
		Assert.equals("-0:00", Format.remaining(252, 252));
	}

	function testParseRoundTrip() {
		Assert.equals(47, Format.parseTimecode("0:47"));
		Assert.equals(205, Format.parseTimecode("-3:25"));
		Assert.isNull(Format.parseTimecode("bad"));
		Assert.isNull(Format.parseTimecode("1:99"));
	}
}
