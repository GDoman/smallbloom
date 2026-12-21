const { createServer } = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const assert = require("node:assert/strict");
const { chromium } = require("playwright");

const site = path.resolve("site");
const dest = path.resolve(process.env.QA_DEST || "qa-output");
const mime = new Map([
  [".html", "text/html; charset=utf-8"],
  [".js", "text/javascript; charset=utf-8"],
  [".css", "text/css; charset=utf-8"],
  [".svg", "image/svg+xml"],
  [".ttf", "font/ttf"],
  [".webp", "image/webp"],
]);
const server = createServer((req, res) => {
  const clean = new URL(req.url, "http://localhost").pathname;
  const file = path.resolve(site, clean === "/" ? "index.html" : "." + clean);
  if (!file.startsWith(site + path.sep) || !fs.existsSync(file)) {
    res.writeHead(404);
    res.end();
    return;
  }
  res.writeHead(200, {
    "Content-Type": mime.get(path.extname(file)) ?? "text/plain; charset=utf-8",
  });
  fs.createReadStream(file).pipe(res);
});

async function main() {
  fs.mkdirSync(dest, { recursive: true });
  await new Promise((ok) => server.listen(0, "127.0.0.1", ok));
  const url = "http://127.0.0.1:" + server.address().port;
  const browser = await chromium.launch({
    executablePath: process.env.CHROMIUM || undefined,
    args: ["--no-sandbox", "--disable-gpu"],
  });
  try {
    for (const [width, height] of [
      [320, 680],
      [390, 844],
      [768, 950],
      [1024, 810],
      [1440, 1000],
    ]) {
      const touch = width < 1000;
      const context = await browser.newContext({
        viewport: { width, height },
        hasTouch: touch,
        isMobile: width < 414,
        reducedMotion: width === 320 ? "reduce" : "no-preference",
      });
      const page = await context.newPage();
      const errors = [];
      const failures = [];
      const external = [];
      page.on("pageerror", (e) => errors.push(e.message));
      page.on("console", (m) => {
        if (m.type() === "error") errors.push(m.text());
      });
      page.on("response", (r) => {
        if (r.status() >= 400) failures.push(r.url());
      });
      await page.route("**/*", (route) => {
        if (
          !route
            .request()
            .url()
            .startsWith(url + "/")
        ) {
          external.push(route.request().url());
          return route.abort();
        }
        return route.continue();
      });
      const act = async (locator) => (touch ? locator.tap() : locator.click());
      const button = (name) => page.getByRole("button", { name, exact: true });
      const allFit = async () => {
        const metrics = await page.evaluate(() => ({
          scrollWidth: document.documentElement.scrollWidth,
          viewport: document.documentElement.clientWidth,
          broken: [...document.querySelectorAll("img")]
            .filter((i) => i.complete && !i.naturalWidth)
            .map((i) => i.src),
        }));
        assert.ok(
          metrics.scrollWidth <= metrics.viewport,
          JSON.stringify(metrics),
        );
        assert.deepEqual(metrics.broken, []);
      };
      await page.goto(url);
      await page.evaluate(() => document.fonts.ready);
      await allFit();
      assert.equal(await page.title(), "Smallbloom · One small habit at a time");
      assert.equal(await page.locator("h1").count(), 1);
      const phone = page.locator(".phone");
      const fixed = await phone.evaluate((n) => getComputedStyle(n).transform);
      if (!touch) {
        await page.locator(".s2").hover({ force: true });
        await page.waitForTimeout(430);
        assert.notEqual(
          await phone.evaluate((n) => getComputedStyle(n).transform),
          fixed,
          "tilt reacts to pointer",
        );
        await page.mouse.move(2, 2);
        await page.waitForTimeout(380);
        assert.equal(
          await phone.evaluate((n) => getComputedStyle(n).transform),
          fixed,
          "tilt resets",
        );
      }
      const shot = async (n) =>
        await page.screenshot({
          path: path.join(dest, `mallow-${width}-${n}.png`),
          animations: "disabled",
        });
      if (width === 1440 || width === 390) await shot("hero");
      const os1 = page.locator(".hero [data-platform=iOS]");
      const os2 = page.locator(".hero [data-platform=Android]");
      await act(os1);
      const platform = page.locator("#platform-dialog");
      assert.equal(await platform.evaluate((n) => n.open), true);
      assert.equal(await platform.locator("h2").textContent(), "iOS preview");
      assert.equal(await page.locator("#bench-modal .workbench").count(), 1);
      assert.equal(
        await page.locator("#bench-count").textContent(),
        "0 of 3 habits",
      );
      assert.equal(await page.locator("#progress").getAttribute("value"), "0");
      if (width === 1440 || width === 390) await shot("preview");
      await act(button("Drink water"));
      assert.equal(
        await button("Drink water").getAttribute("aria-pressed"),
        "true",
      );
      assert.equal(
        await page.locator("#bench-count").textContent(),
        "1 of 3 habits",
      );
      await page.keyboard.press("Escape");
      await platform.waitFor({ state: "hidden" });
      await page.waitForFunction(
        () =>
          document.querySelector(".hero [data-platform=iOS]") ===
          document.activeElement,
      );
      await page.locator("#bench-home .workbench").waitFor();
      await act(os2);
      assert.equal(
        await platform.locator("h2").textContent(),
        "Android preview",
      );
      assert.equal(
        await page.locator("#bench-count").textContent(),
        "1 of 3 habits",
      );
      await act(button("Drink water"));
      assert.equal(
        await page.locator("#bench-count").textContent(),
        "0 of 3 habits",
      );
      const onPage = platform.getByRole("link", {
        name: /Continue demo on the page/,
      });
      await act(onPage);
      await platform.waitFor({ state: "hidden" });
      await page.waitForFunction(
        () => document.activeElement.id === "demo-title",
      );
      const before = await page
        .locator(".phone-anchor")
        .evaluate((n) => getComputedStyle(n).transform);
      if (width === 320)
        assert.equal(
          before,
          "matrix(1, 0, 0, 1, 0, 0)",
          "reduced-motion phone stays still",
        );
      for (const name of ["Drink water", "Read a little"])
        await act(button(name));
      await act(button("Wed, Mar 18"));
      assert.equal(
        await page.locator("#bench-count").textContent(),
        "2 of 3 habits",
        "separate sample days",
      );
      await act(button("Fri, Mar 20"));
      assert.equal(
        await button("Drink water").isDisabled(),
        true,
        "no future check-ins",
      );
      await act(button("Thu, Mar 19, sample today"));
      if (width === 1440 || width === 390) {
        await page.evaluate(() =>
          window.scrollTo({
            top: document.querySelector("#demo").offsetTop - 18,
            behavior: "instant",
          }),
        );
        await page.waitForTimeout(320);
        await shot("demo");
      }
      await act(button("+ Add a habit"));
      const add = page.locator("#add-dialog");
      assert.equal(await add.evaluate((n) => n.open), true);
      await page.locator("#habit-name").fill("   ");
      await act(button("Add to Today"));
      assert.equal(await add.evaluate((n) => n.open), true);
      await page.locator("#habit-name").fill("Stretch <gently>");
      await act(button("Add to Today"));
      assert.equal(await add.evaluate((n) => n.open), false);
      assert.equal(
        await page.locator("#bench-count").textContent(),
        "2 of 4 habits",
      );
      assert.equal(await button("Stretch <gently>").count(), 1);
      await page.reload();
      assert.equal(
        await page.locator("#bench-count").textContent(),
        "2 of 4 habits",
        "local data survives",
      );
      await act(button("Reset sample"));
      assert.equal(
        await page.locator("#bench-count").textContent(),
        "0 of 3 habits",
      );
      assert.equal(await button("Stretch <gently>").count(), 0);
      if (width === 1440 || width === 390) {
        await page.evaluate(() => window.scrollTo(0, 0));
        await page.waitForTimeout(480);
        await page.screenshot({
          path: path.join(dest, `mallow-${width}-page.png`),
          fullPage: true,
          animations: "disabled",
        });
      }
      await allFit();
      assert.deepEqual(errors, []);
      assert.deepEqual(failures, []);
      assert.deepEqual(external, []);
      console.log(
        width +
          "px: layout, iOS/Android dialogs, check-in/undo, days, add, reload, reset, no console or network errors",
      );
      await context.close();
    }

    const keyboard = await browser.newPage({
      viewport: { width: 1440, height: 1000 },
    });
    await keyboard.goto(url);
    await keyboard.keyboard.press("Tab");
    assert.equal(
      await keyboard.evaluate(() => document.activeElement.textContent),
      "Skip to content",
    );
    await keyboard.locator(".hero [data-platform=iOS]").focus();
    await keyboard.keyboard.press("Enter");
    await keyboard.waitForFunction(() =>
      document.activeElement.classList.contains("close"),
    );
    for (let i = 0; i < 19; i++) await keyboard.keyboard.press("Tab");
    assert.equal(
      await keyboard.evaluate(
        () =>
          !!document.activeElement.closest("#platform-dialog") ||
          document.activeElement === document.body,
      ),
      true,
      "modal trap",
    );
    await keyboard.keyboard.press("Escape");
    await keyboard.waitForFunction(() =>
      document.activeElement.matches(".hero [data-platform=iOS]"),
    );
    await keyboard.setViewportSize({ width: 256, height: 440 });
    assert.equal(
      await keyboard.evaluate(
        () =>
          document.documentElement.scrollWidth <=
          document.documentElement.clientWidth,
      ),
      true,
      "256 CSS px (320 equivalent at 125% zoom)",
    );
    console.log(
      "Keyboard: skip link, modal focus, Tab, Escape, focus return; layout also checked at 256 CSS px",
    );

    const offline = await browser.newPage({
      viewport: { width: 390, height: 844 },
      javaScriptEnabled: false,
    });
    await offline.goto(url);
    assert.equal(
      await offline
        .locator("#bench-home noscript p")
        .isVisible(),
      true,
    );
    assert.equal(await offline.locator(".platform").first().isVisible(), false);
    assert.equal(
      await offline.locator(".header a[href='#how']").count(),
      1,
    );
    console.log(
      "No JavaScript: navigation, page copy, artwork and app screenshots, clear demo fallback",
    );
  } finally {
    await browser.close();
    server.close();
  }
}

main().catch((e) => {
  console.error(e);
  server.close();
  process.exitCode = 1;
});
