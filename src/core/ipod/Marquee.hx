package core.ipod;

/** Container/content measurements for a marquee line (px). **/
typedef MarqueeMetrics = {
	containerWidth:Float,
	contentWidth:Float,
};

/** A sampled marquee frame. **/
typedef MarqueeFrame = {
	overflow:Bool,
	translateX:Float,
	cycleDistance:Float,
	cycleDurationMs:Float,
};

/** Loop = seamless side-by-side crawl; reset = scroll-then-snap-back. **/
enum abstract MarqueeMode(String) to String {
	var Loop = "loop";
	var Reset = "reset";
}

/**
	Pure marquee timeline math — a port of `/data/v0-ipod/packages/lib/marquee.ts`.
	`frame(metrics, elapsedMs, staggerIndex, mode)` is deterministic: same inputs,
	same offset, on any renderer. Non-overflowing text never animates.
**/
class Marquee {
	public static inline final SPEED_PX_PER_SECOND = 16.0;
	public static inline final LOOP_GAP_PX = 80.0;
	public static inline final START_DELAY_MS = 2500.0;
	public static inline final END_PAUSE_MS = 1500.0;
	public static inline final STAGGER_MS = 600.0;

	public static function hasOverflow(m:MarqueeMetrics):Bool {
		return m.contentWidth > m.containerWidth + 1;
	}

	public static function scrollDistance(m:MarqueeMetrics, mode:MarqueeMode):Float {
		if (mode == Reset) {
			return Math.max(0, m.contentWidth - m.containerWidth);
		}
		return m.contentWidth + LOOP_GAP_PX;
	}

	public static function cycleDurationMs(m:MarqueeMetrics, mode:MarqueeMode):Float {
		final dist = scrollDistance(m, mode);
		if (dist <= 0) {
			return 0;
		}
		final scrollTime = dist / SPEED_PX_PER_SECOND * 1000;
		return mode == Reset ? START_DELAY_MS + scrollTime + END_PAUSE_MS : START_DELAY_MS + scrollTime;
	}

	/** Sample the offset at `elapsedMs`, with per-line stagger. **/
	public static function frame(m:MarqueeMetrics, elapsedMs:Float, staggerIndex:Int = 0, mode:MarqueeMode = Loop):MarqueeFrame {
		final overflow = hasOverflow(m);
		final dist = scrollDistance(m, mode);

		if (!overflow || dist <= 0) {
			return {
				overflow: overflow,
				translateX: 0,
				cycleDistance: 0,
				cycleDurationMs: 0
			};
		}

		final scrollTime = dist / SPEED_PX_PER_SECOND * 1000;
		final cycle = cycleDurationMs(m, mode);
		final adjusted = Math.max(0, elapsedMs - staggerIndex * STAGGER_MS);
		final phase = (adjusted % cycle + cycle) % cycle;

		var translateX = 0.0;
		if (phase <= START_DELAY_MS) {
			translateX = 0;
		} else if (mode == Reset && phase > START_DELAY_MS + scrollTime) {
			translateX = -dist;
		} else {
			final t = (phase - START_DELAY_MS) / scrollTime;
			translateX = -dist * t;
		}

		return {
			overflow: overflow,
			translateX: translateX,
			cycleDistance: dist,
			cycleDurationMs: cycle
		};
	}
}
