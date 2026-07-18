import { test, expect } from "@playwright/test";

// Drives the built web shell end-to-end against the reference "feel" numbers.
// Each test starts from a cleared localStorage so state is deterministic.

test.beforeEach(async ({ page }) => {
	await page.goto("/");
	await page.evaluate(() => localStorage.clear());
	await page.reload();
	await page.waitForSelector(".device");
});

test("renders the device at reference geometry", async ({ page }) => {
	const device = page.locator(".device");
	const box = await device.boundingBox();
	// machinedGeometry(580): shell 346.3 × 580 (scaled by --fit; check ratio via vars).
	const dims = await page.evaluate(() => {
		const d = document.querySelector(".device") as HTMLElement;
		const art = document.querySelector(".np-artwork")!.getBoundingClientRect();
		const wheel = document.querySelector(".wheel")!.getBoundingClientRect();
		return {
			shellW: d.style.getPropertyValue("--shell-w"),
			shellH: d.style.getPropertyValue("--shell-h"),
			wheel: Math.round(wheel.width),
			artwork: Math.round(art.width),
		};
	});
	expect(dims.shellW).toBe("346.3px");
	expect(dims.shellH).toBe("580px");
	expect(dims.wheel).toBe(213); // 212.9 rounded
	expect(dims.artwork).toBe(132);
	expect(box).not.toBeNull();
	await page.screenshot({ path: "test-results/device-nowplaying.png" });
});

test("boots on the Chamakay seed", async ({ page }) => {
	await expect(page.locator(".np-title")).toHaveText("Chamakay");
	await expect(page.locator(".np-artist")).toHaveText("Blood Orange");
	await expect(page.locator(".np-elapsed")).toHaveText("0:47");
	await expect(page.locator(".np-remaining")).toHaveText("-3:25");
});

test("menu navigation and select opens Now Playing", async ({ page }) => {
	await page.locator(".wheel-menu").click(); // direct mode: to menu
	await expect(page.locator(".device")).toHaveAttribute("data-screen", "menu");
	// ArrowDown cycles highlight; Music is index 0, move to it via ArrowUp is a no-op wrap.
	await expect(page.locator(".menu-row.selected .menu-label")).toHaveText("Music");
	await page.keyboard.press("Enter"); // select Music
	await expect(page.locator(".device")).toHaveAttribute("data-screen", "now-playing");
});

test("wheel seek steps 2s; Prev/Next skip 15s", async ({ page }) => {
	// Seed is Now Playing at 0:47.
	await page.keyboard.press("ArrowDown"); // wheel tick +1 → +2s
	await expect(page.locator(".np-elapsed")).toHaveText("0:49");
	await page.keyboard.press("ArrowRight"); // Next → +15s
	await expect(page.locator(".np-elapsed")).toHaveText("1:04");
	await page.keyboard.press("ArrowLeft"); // Prev → −15s
	await expect(page.locator(".np-elapsed")).toHaveText("0:49");
});

test("edit mode toggles and title edits persist", async ({ page }) => {
	await page.keyboard.press("Enter"); // Center on Now Playing → edit mode
	await expect(page.locator(".device")).toHaveAttribute("data-editing", "true");
	const title = page.locator(".np-edit").first();
	await title.fill("Uncle ACE");
	await page.keyboard.press("Enter"); // lock editing
	await expect(page.locator(".device")).toHaveAttribute("data-editing", "false");
	await expect(page.locator(".np-title")).toHaveText("Uncle ACE");
});

test("edit mode: rating, track, and timecode editors", async ({ page }) => {
	await page.keyboard.press("Enter"); // Center → edit mode
	await expect(page.locator(".device")).toHaveAttribute("data-editing", "true");

	// Rating: click the 5th star → rating 5 (all filled).
	await page.locator(".np-star").nth(4).click();
	await expect(page.locator(".np-star").nth(4)).toHaveText("★");

	// Track number: edit the contenteditable "N" → 3.
	const trackNum = page.locator(".np-tracknum");
	await trackNum.click();
	await page.keyboard.press("ControlOrMeta+A");
	await page.keyboard.type("3");
	await page.keyboard.press("Enter");
	await expect(trackNum).toHaveText("3");

	// Elapsed timecode: edit → 1:00.
	const elapsed = page.locator(".np-elapsed");
	await elapsed.click();
	await page.keyboard.press("ControlOrMeta+A");
	await page.keyboard.press("Delete");
	await page.keyboard.type("1:00");
	await page.keyboard.press("Enter");
	await expect(elapsed).toHaveText("1:00");
});

test("ASCII mode reflects state", async ({ page }) => {
	await page.getByRole("button", { name: "ASCII" }).click();
	const ascii = page.locator(".ascii-pane");
	await expect(ascii).toBeVisible();
	await expect(ascii).toContainText("Chamakay");
});

test("colour change previews live and persists across reload", async ({ page }) => {
	await page.getByRole("button", { name: "Colours" }).click();
	await page.locator(".toolbox-hex-input").fill("#cc3366");
	await page.locator(".toolbox-hex-apply").click();
	const skin = await page.evaluate(() => (document.querySelector(".device") as HTMLElement).style.getPropertyValue("--skin"));
	expect(skin).toBe("#cc3366");
	await page.reload();
	await page.waitForSelector(".device");
	const after = await page.evaluate(() => (document.querySelector(".device") as HTMLElement).style.getPropertyValue("--skin"));
	expect(after).toBe("#cc3366");
});

test("state persists across reload", async ({ page }) => {
	await page.keyboard.press("ArrowDown"); // 0:47 → 0:49
	await expect(page.locator(".np-elapsed")).toHaveText("0:49");
	await page.reload();
	await page.waitForSelector(".device");
	await expect(page.locator(".np-elapsed")).toHaveText("0:49");
});
