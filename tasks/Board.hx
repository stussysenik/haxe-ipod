import haxe.Json;
import sys.io.File;

/**
	The derived board — `./status.sh` is a two-line wrapper over this.
	Reads `tasks/state.json`, `DOCS/PARITY.md` and `DOCS/SUBSTRATE.md` at read
	time and prints wave, unit, parity, substrate, next units and sittings.
	The score lines in the ledgers are output, never input: every number here
	is counted from table rows (PARITY) or the marked rows region (SUBSTRATE).
**/
class Board {
	static final SITTINGS = ["REVIEW", "DECIDE", "SCHOLAR", "DEVICE"];

	static function main() {
		final state = readState();
		final parity = Ledgers.countVerdicts(Ledgers.readFile("DOCS/PARITY.md"));
		final substrate = Ledgers.countSubstrate(Ledgers.readFile("DOCS/SUBSTRATE.md"));
		final groups = groupSittings(arrOf(state, "parked"));

		Sys.println("== haxe-ipod board ==");
		Sys.println('Wave ${intOf(state, "wave")} · ${strOf(state, "waveTitle")}');
		Sys.println('Blocked: ' + (boolOf(state, "blocked") ? "yes" : "no"));
		Sys.println('Unit: ' + strOf(state, "task"));
		Sys.println('Parity: ${parity.green} GREEN / ${parity.total} (${parity.red} RED · ${parity.unprobed} UNPROBED)');
		Sys.println('Substrate: ${substrate.withRepro}/${substrate.rows} rows with reproduction');

		Sys.println("Next:");
		for (i in 0...3) {
			if (i >= arrOf(state, "next").length) {
				break;
			}
			Sys.println('  ${i + 1}. ' + arrOf(state, "next")[i]);
		}

		for (unit in arrOf(state, "next")) {
			for (sitting in SITTINGS) {
				if (StringTools.startsWith(unit, sitting + " —")) {
					Sys.println('MISFILED: "$unit" belongs in ${sitting} sitting');
				}
			}
		}

		Sys.println("Sittings:");
		for (group in groups) {
			if (group.items.length == 0) {
				continue;
			}
			Sys.println('  ${group.sitting} (${group.items.length})');
			for (item in group.items) {
				Sys.println('    - ' + item);
			}
		}
	}

	static function readState():Dynamic {
		return try Json.parse(Ledgers.readFile("tasks/state.json")) catch (e:Dynamic) {
			Sys.println('FAIL: tasks/state.json is not valid JSON — ${Std.string(e)}');
			Sys.exit(1);
			null;
		}
	}

	static function groupSittings(parked:Array<String>):Array<{sitting:String, items:Array<String>}> {
		final groups:Array<{sitting:String, items:Array<String>}> = [];
		for (sitting in SITTINGS) {
			groups.push({sitting: sitting, items: []});
		}
		for (item in parked) {
			final dash = item.indexOf(" — ");
			final sitting = dash < 0 ? item : item.substr(0, dash);
			var group = null;
			for (g in groups) {
				if (g.sitting == sitting) {
					group = g;
				}
			}
			if (group == null) {
				group = {sitting: sitting, items: []};
				groups.push(group);
			}
			group.items.push(item);
		}
		return groups;
	}

	static inline function field(d:Dynamic, name:String):Dynamic {
		return d == null ? null : Reflect.field(d, name);
	}

	static function strOf(d:Dynamic, name:String):String {
		final v = field(d, name);
		return Std.isOfType(v, String) ? (v : String) : "";
	}

	static function intOf(d:Dynamic, name:String):Int {
		final v = field(d, name);
		return Std.isOfType(v, Int) ? (v : Int) : 0;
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
}
