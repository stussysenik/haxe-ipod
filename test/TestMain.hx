import utest.Runner;
import utest.ui.Report;
import utest.ui.common.ResultAggregator;

/**
	Single entry point for the core suite. The same compiled sources run on
	interp, node-js, and hl (see build/core-*.hxml). Add suites here.

	Exit code is forced non-zero on any failure/error so `make test` and CI
	fail loudly on every target. This harness lives in test/ (not src/core),
	so target-conditional exit code is allowed here.
**/
class TestMain {
	public static function main() {
		final runner = new Runner();
		runner.addCase(new core.BootstrapTest());
		runner.addCase(new core.ReducerTest());
		runner.addCase(new core.GeometryTest());
		runner.addCase(new core.ColorTest());
		runner.addCase(new core.WheelTest());
		runner.addCase(new core.MarqueeTest());
		runner.addCase(new core.BatteryTest());
		runner.addCase(new core.OsTest());
		runner.addCase(new core.PersistenceTest());
		runner.addCase(new core.FormatTest());
		runner.addCase(new core.AsciiViewTest());

		Report.create(runner);

		final aggregator = new ResultAggregator(runner, true);
		aggregator.onComplete.add(result -> {
			if (!result.stats.isOk) {
				exit(1);
			}
		});

		runner.run();
	}

	static inline function exit(code:Int):Void {
		#if sys
		Sys.exit(code);
		#elseif nodejs
		js.Syntax.code("process.exit({0})", code);
		#else
		throw 'tests failed (exit $code)';
		#end
	}
}
