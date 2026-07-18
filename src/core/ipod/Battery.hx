package core.ipod;

/**
	Battery simulation — a port of the reference solar drain
	(`ipod-classic-workbench.tsx`). `manual` holds a fixed level; `solar` drains
	while playing at the reference cadence. Pure math; the shell owns the timer.
**/
class Battery {
	/** Solar recompute interval (ms). **/
	public static inline final SOLAR_INTERVAL_MS = 10000;

	public static inline final SOLAR_SENSITIVITY = 0.05;

	/** Level never drops below this — the panel always keeps a trickle. **/
	public static inline final FLOOR = 0.08;

	public static inline final CEILING = 1.0;

	/**
		Next solar level given the starting level and playback progress:
		`start − (start − FLOOR) · progress · SENSITIVITY`, floored at FLOOR.
	**/
	public static function solarLevel(startLevel:Float, currentTime:Int, duration:Int):Float {
		if (duration <= 0) {
			return startLevel;
		}
		final progress = Math.min(currentTime / duration, 1.0);
		final level = startLevel - (startLevel - FLOOR) * progress * SOLAR_SENSITIVITY;
		return Math.max(level, FLOOR);
	}

	/** Clamp a persisted battery level to [FLOOR, CEILING] (persistence spec). **/
	public static function clampPersisted(level:Float):Float {
		return Math.max(FLOOR, Math.min(level, CEILING));
	}
}
