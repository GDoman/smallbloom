const { createServer } = require("node:http");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { chromium } = require("playwright");
const root = path.resolve(process.env.RELEASE_STAGE || "dist-pages");
const out = path.resolve(
  process.env.RELEASE_SCREENSHOTS || "qa-output/release",
);
fs.mkdirSync(out, { recursive: true });
const mime = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css",
  ".js": "application/javascript",
  ".webp": "image/webp",
  ".svg": "image/svg+xml",
  ".ttf": "font/ttf",
  ".otf": "font/otf",
  ".json": "application/json",
  ".wasm": "application/wasm",
  ".png": "image/png",
};
const requests = new Set();
const rawHeaders = fs.readFileSync(path.join(root, "_headers"), "utf8");
const headers = Object.fromEntries(
  rawHeaders
    .trim()
    .split("\n")
    .slice(1)
    .map((s) =>
      s
        .trim()
        .split(/: (.+)/)
        .slice(0, 2),
    ),
);
const server = createServer((req, res) => {
  let route = new URL(req.url, "http://127.0.0.1").pathname;
  if (route.endsWith("/")) route += "index.html";
  const f = path.resolve(root, "." + route);
  requests.add(route);
  if (
    !f.startsWith(root + path.sep) ||
    !fs.existsSync(f) ||
    !fs.statSync(f).isFile()
  ) {
    res.writeHead(404, { "Content-Type": mime[".html"], ...headers });
    res.end(fs.readFileSync(path.join(root, "404.html")));
    return;
  }
  res.writeHead(200, {
    "Content-Type": mime[path.extname(f)] || "application/octet-stream",
    ...headers,
  });
  fs.createReadStream(f).pipe(res);
});
(async () => {
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  const origin = "http://127.0.0.1:" + server.address().port;
  let browser;
  try {
    browser = await chromium.launch({
      executablePath: process.env.CHROMIUM || undefined,
      args: ["--no-sandbox", "--disable-gpu", "--enable-unsafe-swiftshader"],
    });
    for (const [width, height, touch] of [
      [320, 680, true],
      [393, 852, true],
      [1440, 1000, false],
    ]) {
      const ctx = await browser.newContext({
        viewport: { width, height },
        hasTouch: touch,
        isMobile: touch,
        reducedMotion: "reduce",
        timezoneId: "Europe/Warsaw",
      });
      const p = await ctx.newPage(),
        net = [],
        errs = [],
        bad = [];
      p.on("pageerror", (error) => errs.push(error.message));
      p.on("console", (m) => {
        if (m.type() === "error") errs.push(m.text());
      });
      p.on("response", (response) => {
        if (response.status() >= 400)
          bad.push([response.status(), response.url()]);
      });
      await p.route("**/*", (route) => {
        if (
          !route
            .request()
            .url()
            .startsWith(origin + "/")
        ) {
          net.push(route.request().url());
          return route.abort();
        }
        return route.continue();
      });
      const semantic = async () => {
        await p
          .locator("flt-semantics-placeholder")
          .evaluate((n) => n.click(), null, { timeout: 15000 });
        await p.waitForTimeout(500);
      };
      const act = async (l) => {
        touch
          ? await l.tap({ timeout: 4500 })
          : await l.click({ timeout: 4500 });
        await p.waitForTimeout(280);
      };
      const btn = (n) => p.getByRole("button", { name: n, exact: true }).last();
      const chk = (n) =>
        p.getByRole("checkbox", { name: n, exact: true }).last();
      const progress = (n) =>
        p
          .getByRole("progressbar", {
            name: new RegExp(n + " of [45] habits done"),
          })
          .waitFor({ timeout: 4500 });
      const shot = async (n) =>
        p.screenshot({ path: path.join(out, width + "-" + n + ".png") });
      const landing = await p.goto(origin + "/");
      assert.equal(landing.headers()["x-robots-tag"], "noindex, nofollow");
      await p.evaluate(() => document.fonts.ready);
      assert.ok(
        await p.evaluate(
          () =>
            document.documentElement.scrollWidth <=
            document.documentElement.clientWidth,
        ),
      );
      assert.match(await p.title(), /^Smallbloom/);
      await act(
        p.locator(".hero").getByRole("link", { name: /Open full demo/ }),
      );
      await p.waitForURL(origin + "/demo/");
      assert.match(await p.title(), /^Smallbloom/);
      await semantic();
      assert.equal(await p.getByRole("textbox").count(), 0);
      if (width === 393) await shot("welcome");
      await act(btn("Open sample journal"));
      await progress(2);
      if (width === 393) await shot("today");
      await act(chk("Check in: Drink water"));
      await progress(1);
      await act(btn("Calendar"));
      if (width === 393) await shot("calendar");
      await act(btn("Progress"));
      if (width === 393) await shot("progress");
      await act(btn("Profile"));
      assert.equal(await btn("Lock demo").count(), 0);
      if (width === 393) {
        await shot("profile");
        await act(btn("Add habit"));
        const input = p.getByRole("textbox").first();
        await act(input);
        await p.keyboard.type("Draw a tiny flower");
        await act(btn(/^Start date/));
        await shot("schedule");
        await act(btn("Close"));
      }
      // Flutter first unwinds a non-Today tab on browser Back.
      for(let attempts=0;attempts<3 && p.url()!==origin+"/";attempts++) {
        await p.goBack({timeout:4000});
        await p.waitForTimeout(330);
      }
      await p.waitForURL(origin + "/",{timeout:4000});
      const direct = await p.goto(origin + "/demo/");
      assert.equal(direct.headers()["x-robots-tag"], "noindex, nofollow");
      await semantic();
      await progress(1);
      await p.reload();
      await semantic();
      await progress(1);
      await act(btn("Profile"));
      const reset = btn("Reset demo");
      await p.mouse.move(width / 2, height * 0.58);
      for (let attempt = 0; attempt < 5; attempt++) {
        if ((await reset.count()) > 0) {
          const box = await reset.boundingBox();
          if (box && box.y + box.height < height - 73 && box.y > 0) break;
        }
        await p.mouse.wheel(0, 320);
        await p.waitForTimeout(140);
      }
      await act(reset);
      await act(btn("Reset"));
      await btn("Open sample journal").waitFor();
      await act(btn("Open sample journal"));
      await progress(2);
      const workers = await p.evaluate(async () =>
        navigator.serviceWorker
          ? (await navigator.serviceWorker.getRegistrations()).length
          : 0,
      );
      assert.equal(workers, 0, "no service workers");
      assert.deepEqual(net, []);
      assert.deepEqual(errs, []);
      assert.deepEqual(bad, []);
      console.log(
        width +
          ": landing CTA and direct /demo/, one-click sample, four tabs, back/reload/persistence, reset, no service-worker and no network/console errors",
      );
      await ctx.close();
    }
    assert.ok(
      [...requests].some((r) => r.endsWith("canvaskit.wasm")),
      "CanvasKit loaded",
    );
    assert.ok(
      [...requests]
        .filter((r) => r.includes("canvaskit"))
        .every((r) => r.startsWith("/demo/")),
      "local app prefix",
    );
  } finally {
    if (browser) await browser.close();
    server.close();
  }
})().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
