package core.ipod;

import core.ipod.Model;

/**
	Pure ASCII rendering of the device screen — the `ascii` view mode. Box-drawing
	frame with the live screen content, so any renderer (DOM `<pre>`, terminal,
	export) can print the same green-on-black picture. Reflects model state: the
	menu highlight and Now Playing values update as the model changes.
**/
class AsciiView {
	static inline final WIDTH = 34;

	static function pad(s:String, width:Int):String {
		var out = s.length > width ? s.substr(0, width) : s;
		while (out.length < width) {
			out += " ";
		}
		return out;
	}

	static function line(inner:String):String {
		return "│ " + pad(inner, WIDTH) + " │";
	}

	public static function render(m:WorkbenchModel):String {
		final top = "┌" + rep("─", WIDTH + 2) + "┐";
		final bottom = "└" + rep("─", WIDTH + 2) + "┘";
		final rows:Array<String> = [top];

		if (m.interaction.osScreen == Menu) {
			rows.push(line("RE:MIX"));
			rows.push(line(rep("─", WIDTH)));
			for (i in 0...Os.MENU_ITEMS.length) {
				final marker = i == m.interaction.menuIndex ? "▶ " : "  ";
				rows.push(line(marker + Os.MENU_ITEMS[i].label));
			}
		} else {
			final meta = m.metadata;
			rows.push(line("Now Playing"));
			rows.push(line(rep("─", WIDTH)));
			rows.push(line(meta.title));
			rows.push(line(meta.artist));
			rows.push(line(meta.album));
			rows.push(line(""));
			rows.push(line(stars(meta.rating) + "  " + meta.trackNumber + " of " + meta.totalTracks));
			rows.push(line(Format.timecode(meta.currentTime) + "  " + bar(meta.currentTime, meta.duration) + "  "
				+ Format.remaining(meta.currentTime, meta.duration)));
		}

		rows.push(bottom);
		return rows.join("\n");
	}

	static function stars(rating:Int):String {
		var s = "";
		for (i in 0...5) {
			s += i < rating ? "★" : "☆";
		}
		return s;
	}

	static function bar(current:Int, duration:Int):String {
		final width = 14;
		final filled = duration > 0 ? Std.int(current / duration * width) : 0;
		return "[" + rep("=", filled) + rep(" ", width - filled) + "]";
	}

	static function rep(s:String, n:Int):String {
		var out = "";
		for (_ in 0...(n < 0 ? 0 : n)) {
			out += s;
		}
		return out;
	}
}
