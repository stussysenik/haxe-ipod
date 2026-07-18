package core.ipod;

/**
	Smoke-test anchor for the toolchain. Proves `src/core` compiles and runs,
	target-clean, on interp / node / hl before any real model lands.
	Replaced by the real model in later phases; kept as a trivial pure fn.
**/
final class Bootstrap {
	public static inline final DEVICE:String = "iPod Classic";

	/** Pure, total, no platform imports — the shape every core fn takes. **/
	public static function greeting():String {
		return 'haxe-ipod core online (${DEVICE})';
	}
}
