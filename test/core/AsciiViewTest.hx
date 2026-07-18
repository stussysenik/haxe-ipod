package core;

import utest.Assert;
import utest.Test;
import core.ipod.Model;
import core.ipod.Reducer;
import core.ipod.Intent;
import core.ipod.AsciiView;

/** Phase 5: ASCII view reflects model state (spec: ipod-os view modes). **/
class AsciiViewTest extends Test {
	function testMenuHighlightReflected() {
		var m = Reducer.reduce(Model.createInitial(), SetOsScreen(Menu));
		m = Reducer.reduce(m, SetOsMenuIndex(0));
		final atMusic = AsciiView.render(m);
		Assert.stringContains("▶ Music", atMusic);

		m = Reducer.reduce(m, SetOsMenuIndex(3)); // podcasts
		final atPodcasts = AsciiView.render(m);
		Assert.stringContains("▶ Podcasts", atPodcasts);
		Assert.isFalse(atPodcasts.indexOf("▶ Music") >= 0); // highlight moved
	}

	function testNowPlayingShowsMetadata() {
		final m = Reducer.reduce(Model.createInitial(), SetOsScreen(NowPlaying));
		final out = AsciiView.render(m);
		Assert.stringContains("Chamakay", out);
		Assert.stringContains("0:47", out);
	}
}
