package web;

import js.html.Element;
import js.html.PointerEvent;
import js.html.KeyboardEvent;
import js.Browser;
import core.ipod.Wheel;
import core.ipod.Os;

/**
	Pointer + keyboard input for the click wheel (design D2, spec: click-wheel).
	Pointer angles run through the pure `Wheel` quantizer; presses map to
	`OsButton`s. Button/centre pointer-downs are excluded from rotation.
**/
class Input {
	final renderer:Renderer;
	final onWheelTick:Int->Void;
	final onButton:OsButton->Void;

	var activePointer:Int = -1;
	var lastAngle:Float = 0;

	public function new(renderer:Renderer, onWheelTick:Int->Void, onButton:OsButton->Void) {
		this.renderer = renderer;
		this.onWheelTick = onWheelTick;
		this.onButton = onButton;
		wireWheel();
		wireButtons();
		wireKeyboard();
	}

	function wireWheel():Void {
		final wheel = renderer.wheel;
		wheel.addEventListener("pointerdown", (e:PointerEvent) -> {
			// Exclude the centre button and the four label buttons from rotation.
			final target:Element = cast e.target;
			if (target.closest(".center-button") != null || target.closest(".wheel-label") != null) {
				return;
			}
			activePointer = e.pointerId;
			lastAngle = angle(wheel, e);
			try
				(cast wheel : Dynamic).setPointerCapture(e.pointerId)
			catch (_) {}
			e.preventDefault();
		});
		wheel.addEventListener("pointermove", (e:PointerEvent) -> {
			if (activePointer != e.pointerId) {
				return;
			}
			e.preventDefault();
			final step = Wheel.quantize(lastAngle, angle(wheel, e));
			if (step.tick != 0) {
				onWheelTick(step.tick);
			}
			lastAngle = step.anchor;
		});
		final end = (e:PointerEvent) -> {
			if (activePointer == e.pointerId) {
				activePointer = -1;
			}
		};
		wheel.addEventListener("pointerup", end);
		wheel.addEventListener("pointercancel", end);
		wheel.addEventListener("lostpointercapture", end);
	}

	function angle(wheel:Element, e:PointerEvent):Float {
		final rect = wheel.getBoundingClientRect();
		return Wheel.angleOf(rect.left + rect.width / 2, rect.top + rect.height / 2, e.clientX, e.clientY);
	}

	function wireButtons():Void {
		press(renderer.wheel.querySelector(".wheel-menu"), MenuButton);
		press(renderer.wheel.querySelector(".wheel-prev"), Prev);
		press(renderer.wheel.querySelector(".wheel-next"), Next);
		press(renderer.wheel.querySelector(".wheel-play"), PlayPause);
		press(renderer.centerButton, Center);
	}

	function press(el:Element, button:OsButton):Void {
		if (el == null) {
			return;
		}
		el.addEventListener("click", _ -> onButton(button));
	}

	function wireKeyboard():Void {
		Browser.document.addEventListener("keydown", (e:KeyboardEvent) -> {
			// When a text field has focus, let it own arrows/space/typing; only
			// Enter (commit) and Escape (exit) still act as wheel controls.
			final t:js.html.Element = cast e.target;
			final inInput = t != null && (t.tagName == "INPUT" || t.tagName == "TEXTAREA");
			final inContentEditable = t != null && t.getAttribute("contenteditable") == "true";
			final inEditable = inInput || inContentEditable;
			switch (e.key) {
				case "ArrowDown" if (!inEditable):
					onWheelTick(1);
					e.preventDefault();
				case "ArrowUp" if (!inEditable):
					onWheelTick(-1);
					e.preventDefault();
				case "ArrowRight" if (!inEditable):
					onButton(Next);
				case "ArrowLeft" if (!inEditable):
					onButton(Prev);
				case "Enter" if (!inContentEditable):
					// preventDefault stops a focused wheel button from also
					// firing its native click (which would double-dispatch).
					onButton(Center);
					e.preventDefault();
				case "Escape":
					onButton(MenuButton);
				case " " if (!inEditable):
					onButton(PlayPause);
					e.preventDefault();
				case _:
			}
		});
	}
}
