package web;

import js.html.audio.AudioContext;
import js.html.AudioElement;
import js.Browser;

/**
	The web `AudioFx` adapter (design D2). Two sounds, both ported from the
	reference `effects.ts`: the pooled `click.mp3` for wheel ticks (rewound
	before each replay) and a synthesized 25 ms mechanical center-click.
**/
class Audio {
	final pool:Array<AudioElement> = [];
	var next = 0;
	var ctx:AudioContext = null;

	public function new() {
		// Small pool so rapid ticks overlap cleanly instead of cutting off.
		for (_ in 0...4) {
			final a = Browser.document.createAudioElement();
			a.src = "click.mp3";
			a.preload = "auto";
			pool.push(a);
		}
	}

	/** Wheel-tick click: rewind to 0 and play (reference `playClickAudio`). **/
	public function click():Void {
		final a = pool[next];
		next = (next + 1) % pool.length;
		try {
			a.currentTime = 0;
			a.play();
		} catch (_) {}
	}

	/**
		Synthesized mechanical center-click — the reference `playMechanicalClick`:
		25 ms noise with exp decay, highpass at 2400 Hz, gain 0.18 → 0.001.
	**/
	public function mechanical():Void {
		try {
			if (ctx == null) {
				ctx = new AudioContext();
			}
			final now = ctx.currentTime;
			final duration = 0.025;
			final length = Std.int(ctx.sampleRate * duration);
			final buffer = ctx.createBuffer(1, length, Std.int(ctx.sampleRate));
			final data = buffer.getChannelData(0);
			for (i in 0...length) {
				data[i] = (Math.random() * 2 - 1) * Math.exp(-i / (length * 0.12));
			}
			final noise = ctx.createBufferSource();
			noise.buffer = buffer;
			final filter = ctx.createBiquadFilter();
			filter.type = HIGHPASS;
			filter.frequency.setValueAtTime(2400, now);
			final gain = ctx.createGain();
			gain.gain.setValueAtTime(0.18, now);
			gain.gain.exponentialRampToValueAtTime(0.001, now + duration);
			noise.connect(filter);
			filter.connect(gain);
			gain.connect(ctx.destination);
			noise.start(now);
			noise.stop(now + duration);
		} catch (_) {}
	}
}
