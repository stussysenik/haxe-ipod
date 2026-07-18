package core;

import utest.Assert;
import utest.Test;
import core.ipod.Bootstrap;

/** Smoke test: the core compiles and runs identically on all three targets. **/
class BootstrapTest extends Test {
	function testGreetingMentionsDevice() {
		Assert.stringContains("iPod Classic", Bootstrap.greeting());
	}

	function testDeviceConstant() {
		Assert.equals("iPod Classic", Bootstrap.DEVICE);
	}
}
