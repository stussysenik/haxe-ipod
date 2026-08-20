import haxe.Json;
import sys.io.File;
import sys.FileSystem;

import Ledgers;

/**
	Record integrity. `--check` asserts the three marked regions equal their
	ledgers (naming both numbers on every failure), that the state block
	agrees with `tasks/state.json`, that the queue obeys the sitting
	registry, that all eight records exist, and that the session log is
	append-only with well-formed timestamps. `--write` regenerates the three
	marked regions from the ledgers so no session hand-edits a derived
	number; it never touches a line outside a marked region.
**/
class Records {
	static final SITTINGS = ["REVIEW", "DECIDE", "SCHOLAR", "DEVICE"];

	static final EIGHT_RECORDS = [
		"DOCS/THESIS.md",
		"DOCS/DECISIONS.md",
		"DOCS/READINGS.md",
		"DOCS/PARITY.md",
		"DOCS/SUBSTRATE.md",
		"openspec/changes",
		"tasks/state.json",
		"tasks/session.log"
	];

	static final STATE_ROWS = ["Wave", "Parity", "Substrate", "Blocked", "State recorded"];

	static function main() {
		final args = Sys.args();
		if (args.length == 0) {
			Sys.println('usage: haxe -cp tasks --run Records [--check | --write]');
			Sys.exit(1);
		}
		switch (args[0]) {
			case "--check":
				check();
			case "--write":
				write();
			default:
				Sys.println('FAIL: unknown mode ${args[0]}');
				Sys.exit(1);
		}
	}

	// ── --check ────────────────────────────────────────────────────────

	static function check() {
		var failures = 0;

		for (rec in EIGHT_RECORDS) {
			if (!FileSystem.exists(rec)) {
				Sys.println('FAIL: record $rec is missing — a record cannot be skipped by absence');
				failures++;
			}
		}

		final state = readState();
		final parityMd = Ledgers.readFile("DOCS/PARITY.md");
		final substrateMd = Ledgers.readFile("DOCS/SUBSTRATE.md");
		final thesisMd = Ledgers.readFile("DOCS/THESIS.md");

		final counts = Ledgers.countVerdicts(parityMd);
		final score = parseVerdictScoreRegion(parityMd);
		if (score == null) {
			Sys.println('FAIL: DOCS/PARITY.md score line is unparsable — expected ${Ledgers.renderVerdictScore(counts, "<date>")}');
			failures++;
		} else if (verdictsEqual(score, counts)) {
			Sys.println('PASS PARITY score region == table counts (${Ledgers.renderVerdictScore(counts, "?")})');
		} else {
			Sys.println('FAIL: PARITY score line counts ${Ledgers.renderVerdictScore(score, "?")} but the table has ${Ledgers.renderVerdictScore(counts, "?")}');
			failures++;
		}

		final subCounts = Ledgers.countSubstrate(substrateMd);
		final subScore = parseSubstrateScoreRegion(substrateMd);
		if (subScore == null) {
			Sys.println('FAIL: DOCS/SUBSTRATE.md score line is unparsable — expected ${Ledgers.renderSubstrateScore(subCounts, "<date>")}');
			failures++;
		} else if (substrateEqual(subScore, subCounts)) {
			Sys.println('PASS SUBSTRATE score region == row counts (${Ledgers.renderSubstrateScore(subCounts, "?")})');
		} else {
			Sys.println('FAIL: SUBSTRATE score line counts ${Ledgers.renderSubstrateScore(subScore, "?")} but the rows have ${Ledgers.renderSubstrateScore(subCounts, "?")}');
			failures++;
		}

		final stateBlock = Ledgers.parseStateBlock(thesisMd);
		if (stateBlock == null) {
			Sys.println("FAIL: DOCS/THESIS.md state block is missing or unparsable");
			failures++;
		} else {
			failures += checkStateBlock(stateBlock, state, counts, subCounts);
		}

		final stateParity = field(state, "parity");
		final stateTotal = num(stateParity, "total");
		if (stateTotal == null || Std.int(stateTotal) != counts.total) {
			Sys.println('FAIL: state.json.parity.total is $stateTotal but DOCS/PARITY.md has ${counts.total} rows');
			failures++;
		} else {
			Sys.println('PASS state.json.parity.total == ${counts.total} rows');
		}

		failures += checkQueue(state);
		failures += checkLog(Ledgers.readFile("tasks/session.log"));

		if (failures == 0) {
			Sys.println("records: OK");
		} else {
			Sys.println("records: FAIL");
		}
		Sys.exit(failures == 0 ? 0 : 1);
	}

	static function checkStateBlock(block:Map<String, String>, state:Dynamic, counts:Ledgers.Verdicts, subCounts:Ledgers.SubstrateCounts):Int {
		var failures = 0;
		final wave = intOf(state, "wave");
		final waveTitle = strOf(state, "waveTitle");
		final blocked = boolOf(state, "blocked");
		final waveTotal = countWaves(Ledgers.readFile("DOCS/THESIS.md"));

		final blockWave = block.get("Wave");
		final wantWave = waveTotal == null ? '$wave — $waveTitle' : '$wave of $waveTotal — $waveTitle';
		if (blockWave != wantWave) {
			Sys.println('FAIL: state block Wave row is "$blockWave" but state.json says "$wantWave"');
			failures++;
		}

		final wantParity = '${counts.green} GREEN / ${counts.total}';
		if (block.get("Parity") != wantParity) {
			Sys.println('FAIL: state block Parity row is "${block.get("Parity")}" but DOCS/PARITY.md counts $wantParity');
			failures++;
		}

		final wantSub = '${subCounts.rows} rows · ${subCounts.withRepro} with reproduction';
		if (block.get("Substrate") != wantSub) {
			Sys.println('FAIL: state block Substrate row is "${block.get("Substrate")}" but DOCS/SUBSTRATE.md counts $wantSub');
			failures++;
		}

		final wantBlocked = blocked ? "yes" : "no";
		if (block.get("Blocked") != wantBlocked) {
			Sys.println('FAIL: state block Blocked row is "${block.get("Blocked")}" but state.json says $wantBlocked');
			failures++;
		}

		final recorded = block.get("State recorded");
		final lastLog = Ledgers.lastLogDate(Ledgers.readFile("tasks/session.log"));
		if (recorded == null) {
			Sys.println("FAIL: state block has no State recorded row");
			failures++;
		} else if (lastLog != null && recorded != lastLog) {
			Sys.println('FAIL: state block State recorded row is $recorded but the newest session.log line is dated $lastLog');
			failures++;
		}
		return failures;
	}

	static function checkQueue(state:Dynamic):Int {
		var failures = 0;
		for (item in arrOf(state, "parked")) {
			if (sittingOf(item) == null) {
				Sys.println('FAIL: parked item does not begin with a sitting from the closed registry: "$item"');
				failures++;
			}
		}
		for (item in arrOf(state, "next")) {
			if (sittingOf(item) != null) {
				Sys.println('FAIL: next entry begins with a sitting prefix — MISFILED, belongs in parked: "$item"');
				failures++;
			}
		}
		return failures;
	}

	static function checkLog(log:String):Int {
		var failures = 0;
		var prev:Null<String> = null;
		for (line in log.split("\n")) {
			if (StringTools.trim(line).length == 0) {
				continue;
			}
			if (!LOG_RE.match(line)) {
				Sys.println('FAIL: session.log line does not match $LOG_RE_FORMAT: "$line"');
				failures++;
				continue;
			}
			final ts = LOG_RE.matched(1);
			if (prev != null && ts < prev) {
				Sys.println('FAIL: session.log timestamps not non-decreasing: $prev then $ts');
				failures++;
			}
			prev = ts;
		}
		return failures;
	}

	// ── --write ────────────────────────────────────────────────────────

	static function write() {
		final today = Ledgers.today();

		final parityMd = Ledgers.readFile("DOCS/PARITY.md");
		writeScoreRegion("DOCS/PARITY.md", parityMd, Ledgers.renderVerdictScore(Ledgers.countVerdicts(parityMd), today));

		final substrateMd = Ledgers.readFile("DOCS/SUBSTRATE.md");
		writeScoreRegion("DOCS/SUBSTRATE.md", substrateMd, Ledgers.renderSubstrateScore(Ledgers.countSubstrate(substrateMd), today));

		writeStateBlock(Ledgers.readFile("DOCS/THESIS.md"));
		Sys.println("records: written");
	}

	static function writeScoreRegion(path:String, md:String, newLine:String) {
		final begin = md.indexOf("<!-- score:begin -->");
		final end = md.indexOf("<!-- score:end -->");
		if (begin < 0 || end < 0 || end <= begin) {
			Sys.println('FAIL: $path has no score region — refusing to guess');
			Sys.exit(1);
		}
		final out = md.substring(0, begin + "<!-- score:begin -->".length + 1) + newLine + md.substring(end - 1);
		File.saveContent(path, out);
		Sys.println('wrote $path score region: $newLine');
	}

	static function writeStateBlock(thesisMd:String) {
		final state = readState();
		final counts = Ledgers.countVerdicts(Ledgers.readFile("DOCS/PARITY.md"));
		final subCounts = Ledgers.countSubstrate(Ledgers.readFile("DOCS/SUBSTRATE.md"));
		final waveTotal = countWaves(thesisMd);

		final rows = stateRows(thesisMd);
		if (rows == null) {
			Sys.println("FAIL: DOCS/THESIS.md has no state block — refusing to guess");
			Sys.exit(1);
		}

		final wave = intOf(state, "wave");
		final waveTitle = strOf(state, "waveTitle");
		final want = new Map<String, String>();
		want.set("Wave", waveTotal == null ? '$wave — $waveTitle' : '$wave of $waveTotal — $waveTitle');
		want.set("Parity", '${counts.green} GREEN / ${counts.total}');
		want.set("Substrate", '${subCounts.rows} rows · ${subCounts.withRepro} with reproduction');
		want.set("Blocked", boolOf(state, "blocked") ? "yes" : "no");
		want.set("State recorded", Ledgers.lastLogDate(Ledgers.readFile("tasks/session.log")));

		final rebuilt:Array<String> = [];
		for (row in rows) {
			if (row == "| | |" || row == "|---|---|") {
				rebuilt.push(row);
				continue;
			}
			final cells = row.split("|");
			if (cells.length < 3) {
				rebuilt.push(row);
				continue;
			}
			final label = StringTools.trim(cells[1]);
			if (want.exists(label)) {
				rebuilt.push('| $label | ${want.get(label)} |');
			} else {
				rebuilt.push(row);
			}
		}

		final begin = thesisMd.indexOf("<!-- state:begin -->");
		final end = thesisMd.indexOf("<!-- state:end -->");
		final out = thesisMd.substring(0, begin + "<!-- state:begin -->".length + 1) + rebuilt.join("\n")
			+ thesisMd.substring(end - 1);
		File.saveContent("DOCS/THESIS.md", out);
		Sys.println("wrote DOCS/THESIS.md state block");
	}

	/** The table rows between the state markers, or null when absent. **/
	static function stateRows(md:String):Null<Array<String>> {
		final begin = md.indexOf("<!-- state:begin -->");
		final end = md.indexOf("<!-- state:end -->");
		if (begin < 0 || end < 0 || end <= begin) {
			return null;
		}
		final rows = [];
		for (line in md.substring(begin, end).split("\n")) {
			final t = StringTools.trim(line);
			if (StringTools.startsWith(t, "|")) {
				rows.push(t);
			}
		}
		return rows;
	}

	/** "REVIEW", "DECIDE", "SCHOLAR" or "DEVICE" when the item is prefixed with one. **/
	static function sittingOf(item:String):Null<String> {
		for (s in SITTINGS) {
			if (StringTools.startsWith(item, s + " —")) {
				return s;
			}
		}
		return null;
	}

	/** Number of `**Wave N —` headings in THESIS.md, or null when unparsable. **/
	static function countWaves(md:String):Null<Int> {
		var n = 0;
		for (line in md.split("\n")) {
			if (WAVE_RE.match(line)) {
				n++;
			}
		}
		return n == 0 ? null : n;
	}

	// ── parsing helpers (JSON boundary — guarded Dynamic) ──────────────

	static function readState():Dynamic {
		return try Json.parse(Ledgers.readFile("tasks/state.json")) catch (e:Dynamic) {
			Sys.println('FAIL: tasks/state.json is not valid JSON — ${Std.string(e)}');
			Sys.exit(1);
			null;
		}
	}

	static inline function field(d:Dynamic, name:String):Dynamic {
		return d == null ? null : Reflect.field(d, name);
	}

	static function strOf(d:Dynamic, name:String):Null<String> {
		final v = field(d, name);
		return Std.isOfType(v, String) ? (v : String) : null;
	}

	static function intOf(d:Dynamic, name:String):Null<Int> {
		final v = field(d, name);
		return Std.isOfType(v, Int) ? (v : Int) : (Std.isOfType(v, Float) ? Std.int(v) : null);
	}

	static function num(d:Dynamic, name:String):Null<Float> {
		final v = field(d, name);
		return Std.isOfType(v, Float) ? (v : Float) : (Std.isOfType(v, Int) ? Std.int(v) : null);
	}

	static function boolOf(d:Dynamic, name:String):Bool {
		return field(d, name) == true;
	}

	static function arrOf(d:Dynamic, name:String):Array<String> {
		final v = field(d, name);
		if (!Std.isOfType(v, Array)) {
			return [];
		}
		final out = [];
		for (item in (v : Array<Dynamic>)) {
			if (Std.isOfType(item, String)) {
				out.push((item : String));
			}
		}
		return out;
	}

	static function verdictsEqual(a:Ledgers.Verdicts, b:Ledgers.Verdicts):Bool {
		return a.green == b.green && a.red == b.red && a.webOnly == b.webOnly && a.out == b.out && a.unprobed == b.unprobed;
	}

	static function substrateEqual(a:Ledgers.SubstrateCounts, b:Ledgers.SubstrateCounts):Bool {
		return a.rows == b.rows && a.withRepro == b.withRepro && a.hole == b.hole && a.friction == b.friction && a.brownfield == b.brownfield;
	}

	static function parseVerdictScoreRegion(md:String):Null<Ledgers.Verdicts> {
		final line = scoreLine(md);
		return line == null ? null : Ledgers.parseVerdictScore(line);
	}

	static function parseSubstrateScoreRegion(md:String):Null<Ledgers.SubstrateCounts> {
		final line = scoreLine(md);
		return line == null ? null : Ledgers.parseSubstrateScore(line);
	}

	static function scoreLine(md:String):Null<String> {
		final begin = md.indexOf("<!-- score:begin -->");
		final end = md.indexOf("<!-- score:end -->");
		if (begin < 0 || end < 0 || end <= begin) {
			return null;
		}
		for (line in md.substring(begin, end).split("\n")) {
			final t = StringTools.trim(line);
			if (StringTools.startsWith(t, "**")) {
				return t;
			}
		}
		return null;
	}

	static final LOG_RE = ~/^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}[+-]\d{4}) [A-Z]+ /;
	static final LOG_RE_FORMAT = "^YYYY-MM-DDThh:mm+ZZZZ ROLE ";
	static final WAVE_RE = ~/^\*\*Wave \d+ —/;
}
