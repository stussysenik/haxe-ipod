package core.ipod;

/**
	Pure display formatting — a port of `time-utils.ts`. Timecodes for the Now
	Playing progress readout; shared by every renderer so the port and the
	reference show identical strings.
**/
class Format {
	/** `m:ss` — e.g. 47 → "0:47", 205 → "3:25". Negative/fractional floored. **/
	public static function timecode(seconds:Int):String {
		final safe = seconds < 0 ? 0 : seconds;
		final minutes = Std.int(safe / 60);
		final rem = safe % 60;
		final pad = rem < 10 ? "0" + rem : Std.string(rem);
		return minutes + ":" + pad;
	}

	/** Remaining time as a signed timecode — e.g. 47/252 → "-3:25". **/
	public static function remaining(currentTime:Int, duration:Int):String {
		final left = duration - currentTime;
		return "-" + timecode(left < 0 ? 0 : left);
	}

	/** Parse `m:ss` (leading `-` ignored) back to seconds, or null if invalid. **/
	public static function parseTimecode(value:String):Null<Int> {
		final trimmed = StringTools.trim(value);
		if (trimmed.length == 0) {
			return null;
		}
		final parts = StringTools.replace(trimmed, "-", "").split(":");
		if (parts.length != 2) {
			return null;
		}
		final minutes = Std.parseInt(parts[0]);
		final seconds = Std.parseInt(parts[1]);
		if (minutes == null || seconds == null || minutes < 0 || seconds < 0 || seconds >= 60) {
			return null;
		}
		return minutes * 60 + seconds;
	}
}
