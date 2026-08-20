import sys.io.File;

typedef Verdicts = {
	green:Int,
	red:Int,
	webOnly:Int,
	out:Int,
	unprobed:Int,
	total:Int
}

typedef SubstrateCounts = {
	rows:Int,
	withRepro:Int,
	hole:Int,
	friction:Int,
	brownfield:Int
}

/**
	Shared ledger reading for the factory tools (`Board`, `Records`). One
	parser and one renderer per marked region, so the score lines and the
	state block are produced by exactly one code path and checked against
	the same counts — never typed twice, never checked by a second logic.
**/
class Ledgers {
	public static function readFile(path:String):String {
		return try File.getContent(path) catch (e:Dynamic) {
			Sys.println('FAIL: cannot read $path — ${Std.string(e)}');
			Sys.exit(1);
			"";
		}
	}

	// ── PARITY.md — verdict counts from table rows ────────────────────

	public static function countVerdicts(md:String):Verdicts {
		final v:Verdicts = {green: 0, red: 0, webOnly: 0, out: 0, unprobed: 0, total: 0};
		for (line in md.split("\n")) {
			if (!StringTools.startsWith(line, "|")) {
				continue;
			}
			final cells = line.split("|");
			if (cells.length < 4) {
				continue;
			}
			switch (StringTools.trim(cells[3])) {
				case "GREEN":
					v.green++;
				case "RED":
					v.red++;
				case "WEB-ONLY":
					v.webOnly++;
				case "OUT":
					v.out++;
				case "UNPROBED":
					v.unprobed++;
				default:
			}
		}
		v.total = v.green + v.red + v.webOnly + v.out + v.unprobed;
		return v;
	}

	public static function renderVerdictScore(v:Verdicts, date:String):String {
		return '**${v.green} GREEN · ${v.red} RED · ${v.webOnly} WEB-ONLY · ${v.out} OUT · ${v.unprobed} UNPROBED — as of $date**';
	}

	public static function parseVerdictScore(line:String):Null<Verdicts> {
		final body = StringTools.trim(line);
		if (!StringTools.startsWith(body, "**") || !StringTools.endsWith(body, "**")) {
			return null;
		}
		final inner = body.substr(2, body.length - 4);
		final dash = inner.indexOf(" — as of ");
		if (dash < 0) {
			return null;
		}
		final cells = inner.substr(0, dash).split(" · ");
		if (cells.length != 5) {
			return null;
		}
		final v:Verdicts = {green: 0, red: 0, webOnly: 0, out: 0, unprobed: 0, total: 0};
		for (cell in cells) {
			final kv = cell.split(" ");
			if (kv.length != 2) {
				return null;
			}
			final n = Std.parseInt(kv[0]);
			if (n == null) {
				return null;
			}
			switch (kv[1]) {
				case "GREEN":
					v.green = n;
				case "RED":
					v.red = n;
				case "WEB-ONLY":
					v.webOnly = n;
				case "OUT":
					v.out = n;
				case "UNPROBED":
					v.unprobed = n;
				default:
					return null;
			}
		}
		v.total = v.green + v.red + v.webOnly + v.out + v.unprobed;
		return v;
	}

	// ── SUBSTRATE.md — row counts from the marked rows region ──────────

	public static function countSubstrate(md:String):SubstrateCounts {
		final c:SubstrateCounts = {rows: 0, withRepro: 0, hole: 0, friction: 0, brownfield: 0};
		var inRows = false;
		var inRow = false;
		var rowHasRepro = false;
		for (line in md.split("\n")) {
			if (line.indexOf("<!-- rows:begin -->") >= 0) {
				inRows = true;
				continue;
			}
			if (line.indexOf("<!-- rows:end -->") >= 0) {
				break;
			}
			if (!inRows) {
				continue;
			}
			if (StringTools.startsWith(line, "### ")) {
				if (inRow && rowHasRepro) {
					c.withRepro++;
				}
				inRow = true;
				rowHasRepro = false;
				c.rows++;
				switch (rowKind(line)) {
					case "HOLE":
						c.hole++;
					case "FRICTION":
						c.friction++;
					case "BROWNFIELD":
						c.brownfield++;
					default:
				}
			} else if (inRow && line.indexOf("**Reproduction:**") >= 0) {
				rowHasRepro = true;
			}
		}
		if (inRow && rowHasRepro) {
			c.withRepro++;
		}
		return c;
	}

	public static function renderSubstrateScore(c:SubstrateCounts, date:String):String {
		return '**${c.rows} rows · ${c.withRepro} with reproduction · ${c.hole} HOLE · ${c.friction} FRICTION · ${c.brownfield} BROWNFIELD — as of $date**';
	}

	public static function parseSubstrateScore(line:String):Null<SubstrateCounts> {
		final body = StringTools.trim(line);
		if (!StringTools.startsWith(body, "**") || !StringTools.endsWith(body, "**")) {
			return null;
		}
		final inner = body.substr(2, body.length - 4);
		final dash = inner.indexOf(" — as of ");
		if (dash < 0) {
			return null;
		}
		final cells = inner.substr(0, dash).split(" · ");
		if (cells.length != 5) {
			return null;
		}
		final nums = [];
		for (cell in cells) {
			final kv = cell.split(" ");
			if (kv.length == 0) {
				return null;
			}
			final n = Std.parseInt(kv[0]);
			if (n == null) {
				return null;
			}
			nums.push(n);
		}
		return {rows: nums[0], withRepro: nums[1], hole: nums[2], friction: nums[3], brownfield: nums[4]};
	}

	// ── THESIS.md — the state block ────────────────────────────────────

	public static function parseStateBlock(md:String):Null<Map<String, String>> {
		final begin = md.indexOf("<!-- state:begin -->");
		final end = md.indexOf("<!-- state:end -->");
		if (begin < 0 || end < 0 || end <= begin) {
			return null;
		}
		final rows = new Map<String, String>();
		for (line in md.substring(begin, end).split("\n")) {
			final t = StringTools.trim(line);
			if (!StringTools.startsWith(t, "|")) {
				continue;
			}
			final cells = t.split("|");
			if (cells.length < 3) {
				continue;
			}
			final label = StringTools.trim(cells[1]);
			final value = StringTools.trim(cells[2]);
			if (label.length > 0 && value.length > 0 && label != "-" && value != "-") {
				rows.set(label, value);
			}
		}
		return rows;
	}

	public static function renderStateBlock(wave:Int, waveTitle:String, v:Verdicts, sub:SubstrateCounts, blocked:Bool, recorded:String):String {
		return "| | |\n|---|---|\n" + '| Wave | $wave · $waveTitle |\n' + '| Parity | ${v.green} GREEN / ${v.total} |\n'
			+ '| Substrate | ${sub.rows} rows · ${sub.withRepro} with reproduction |\n' + '| Blocked | ' + (blocked ? "yes" : "no") + ' |\n'
			+ '| State recorded | $recorded |';
	}

	// ── shared bits ────────────────────────────────────────────────────

	/** "### 2026-08-01 · FRICTION · Title" → "FRICTION". **/
	static function rowKind(header:String):String {
		final parts = StringTools.trim(header.substr(4)).split(" · ");
		return parts.length >= 2 ? parts[1] : "";
	}

	public static function today():String {
		return DateTools.format(Date.now(), "%Y-%m-%d");
	}

	static final LOG_RE = ~/^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}[+-]\d{4}) [A-Z]+ /;

	/** Date of the newest session.log line, or null when none matches. **/
	public static function lastLogDate(log:String):Null<String> {
		var last:Null<String> = null;
		for (line in log.split("\n")) {
			if (LOG_RE.match(line)) {
				last = LOG_RE.matched(1);
			}
		}
		return last == null ? null : last.substr(0, 10);
	}
}
