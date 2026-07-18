package core.ipod;

/** One quantizer step: a tick direction (−1, 0, +1) and the new anchor angle. **/
typedef WheelStep = {
	tick:Int,
	anchor:Float,
};

/**
	Pure click-wheel rotation quantizer — the angle-stream half of the reference
	wheel interaction (`controls/ipod-click-wheel.tsx`). The shell feeds pointer
	angles about the wheel centre; this emits ±1 ticks. No DOM, no state held
	here: the caller owns the anchor and threads it back in.
**/
class Wheel {
	/** A tick fires only when the accumulated delta strictly exceeds this. **/
	public static inline final TICK_THRESHOLD_DEG = 15.0;

	/** Pointer angle (degrees) about a wheel centre — `atan2(y−cy, x−cx)`. **/
	public static inline function angleOf(cx:Float, cy:Float, x:Float, y:Float):Float {
		return Math.atan2(y - cy, x - cx) * 180 / Math.PI;
	}

	/** Normalize an angle delta into (−180, 180], collapsing the ±180° seam so
		a +179°→−179° crossing reads as +2°, not −358°. **/
	public static function normalizeDelta(delta:Float):Float {
		var d = delta;
		if (d > 180) {
			d -= 360;
		}
		if (d < -180) {
			d += 360;
		}
		return d;
	}

	/**
		Given the anchor angle and the current pointer angle, decide whether a
		tick fires. When it does, the anchor resets to the current angle (the
		reference restarts accumulation from the tick position).
	**/
	public static function quantize(anchorDeg:Float, currentDeg:Float):WheelStep {
		final delta = normalizeDelta(currentDeg - anchorDeg);
		if (Math.abs(delta) > TICK_THRESHOLD_DEG) {
			return {tick: delta > 0 ? 1 : -1, anchor: currentDeg};
		}
		return {tick: 0, anchor: anchorDeg};
	}
}
