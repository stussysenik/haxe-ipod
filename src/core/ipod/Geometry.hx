package core.ipod;

typedef ShellGeometry = {
	width:Float,
	height:Float,
	radius:Float,
	innerRadius:Float,
	paddingX:Float,
	paddingTop:Float,
	paddingBottom:Float,
	controlMarginTop:Float,
};

typedef ScreenGeometry = {
	frameWidth:Float,
	frameHeight:Float,
	outerRadius:Float,
	innerRadius:Float,
};

typedef WheelGeometry = {
	size:Float,
	centerSize:Float,
};

typedef MachinedGeometry = {
	shell:ShellGeometry,
	screen:ScreenGeometry,
	wheel:WheelGeometry,
};

/**
	Device face geometry derived from Apple's millimetre engineering drawing —
	a port of `machinedGeometry` (`/data/v0-ipod/packages/lib/ipod-classic-presets.ts`).

	Every pixel token is projected from the mm ground truth via
	`px = mm · (shellHeightPx / bodyHeightMm)`, so a preset can never drift from
	the drawing. The one bridge for shell outline, screen aperture, and wheel
	circles; content tokens (fonts, status bar) stay hand-tuned per preset.
**/
class Geometry {
	// ── Mechanical ground truth (millimetres), from the dimensional drawing ──
	public static inline final BODY_WIDTH_MM = 61.8;
	public static inline final BODY_HEIGHT_MM = 103.5;
	public static inline final BODY_CORNER_RADIUS_MM = 6.4;
	public static inline final BODY_DEPTH_THIN_MM = 10.5;
	public static inline final BODY_DEPTH_THICK_MM = 13.5;

	public static inline final SCREEN_APERTURE_WIDTH_MM = 52.0;
	public static inline final SCREEN_APERTURE_HEIGHT_MM = 39.5;
	public static inline final SCREEN_APERTURE_CENTER_FROM_TOP_MM = 24.7;
	public static inline final SCREEN_CORNER_RADIUS_MM = 3.0;

	public static inline final WHEEL_DIAMETER_MM = 38.0;
	public static inline final WHEEL_BUTTON_DIAMETER_MM = 13.7;
	public static inline final WHEEL_CENTER_FROM_BOTTOM_MM = 30.4;

	/** Fraction of the touch annulus (rim→button) where the labels seat. **/
	public static inline final WHEEL_LABEL_SEAT = 0.5;

	/** Round to 0.1 px — drawing precision without noisy fractions. **/
	static inline function r1(v:Float):Float {
		return Math.round(v * 10) / 10;
	}

	/**
		Project the mm ground truth into pixel tokens at a shell height.
		Mirrors the reference exactly, including the 0.1 px rounding of every
		derived token (raw height passes through unrounded).
	**/
	public static function machined(shellHeightPx:Float):MachinedGeometry {
		final px = (v:Float) -> v * shellHeightPx / BODY_HEIGHT_MM;

		final apertureTopMm = SCREEN_APERTURE_CENTER_FROM_TOP_MM - SCREEN_APERTURE_HEIGHT_MM / 2;
		final sideRevealMm = (BODY_WIDTH_MM - SCREEN_APERTURE_WIDTH_MM) / 2;
		final wheelTopFromTopMm = BODY_HEIGHT_MM - WHEEL_CENTER_FROM_BOTTOM_MM - WHEEL_DIAMETER_MM / 2;
		final apertureBottomMm = apertureTopMm + SCREEN_APERTURE_HEIGHT_MM;

		final radius = r1(px(BODY_CORNER_RADIUS_MM));
		final outerRadius = r1(px(SCREEN_CORNER_RADIUS_MM));

		return {
			shell: {
				width: r1(px(BODY_WIDTH_MM)),
				height: shellHeightPx,
				radius: radius,
				innerRadius: r1(radius - 1),
				paddingX: r1(px(sideRevealMm)),
				paddingTop: r1(px(apertureTopMm)),
				paddingBottom: r1(px(WHEEL_CENTER_FROM_BOTTOM_MM - WHEEL_DIAMETER_MM / 2)),
				controlMarginTop: r1(px(wheelTopFromTopMm - apertureBottomMm)),
			},
			screen: {
				frameWidth: r1(px(SCREEN_APERTURE_WIDTH_MM)),
				frameHeight: r1(px(SCREEN_APERTURE_HEIGHT_MM)),
				outerRadius: outerRadius,
				// Content frame shares the aperture radius exactly (see reference note).
				innerRadius: outerRadius,
			},
			wheel: {
				size: r1(px(WHEEL_DIAMETER_MM)),
				centerSize: r1(px(WHEEL_BUTTON_DIAMETER_MM)),
			},
		};
	}

	/**
		Distance (px) from the wheel's outer rim to a label's optical centre.
		All four labels share this one seat → radial symmetry by construction.
	**/
	public static function wheelLabelSeatPx(wheel:WheelGeometry):Float {
		final bandPx = (wheel.size - wheel.centerSize) / 2;
		return r1(bandPx * WHEEL_LABEL_SEAT);
	}
}
