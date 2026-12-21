const { chromium } = require("playwright");
const fs = require("node:fs");
const http = require("node:http");
const path = require("node:path");
const assert = require("node:assert/strict");

const root = path.resolve("build/web");
const dest = path.resolve(process.env.QA_DIR || "build/screens");
fs.mkdirSync(dest, { recursive: true });
const mime = {
  ".html": "text/html",
  ".js": "application/javascript",
  ".wasm": "application/wasm",
  ".json": "application/json",
  ".css": "text/css",
  ".ttf": "font/ttf",
  ".otf": "font/otf",
  ".png": "image/png",
};
const server = http.createServer((req, res) => {
  let file = path.resolve(root, "." + decodeURI(req.url.split("?")[0]));
  if (file === root) file = path.join(root, "index.html");
  if (
    !file.startsWith(root + path.sep) ||
    !fs.existsSync(file) ||
    !fs.statSync(file).isFile()
  ) {
    res.writeHead(404);
    res.end();
    return;
  }
  res.writeHead(200, {
    "Content-Type": mime[path.extname(file)] || "application/octet-stream",
  });
  fs.createReadStream(file).pipe(res);
});
server.listen(0, "127.0.0.1", async () => {
  const browser = await chromium.launch({
    executablePath: process.env.CHROMIUM || undefined,
    args: ["--disable-gpu", "--no-sandbox", "--enable-unsafe-swiftshader"],
  });
  try {
    for (const [width, height] of [
      [393, 852],
      [320, 640],
    ]) {
      const ctx = await browser.newContext({
        viewport: { width, height },
        deviceScaleFactor: 1,
        hasTouch: true,
        isMobile: true,
        reducedMotion: width === 320 ? "reduce" : "no-preference",
        timezoneId: "Europe/Warsaw",
      });
      const page = await ctx.newPage();
      const errors = [];
      await page.route("**/*", (r) =>
        r.request().url().startsWith("http://127.0.0.1:")
          ? r.continue()
          : r.abort(),
      );
      page.on("pageerror", (e) => {
        errors.push(e.message);
        console.log(e.message);
      });
      page.on("console", (e) => {
        if (e.type() === "error") console.log(e.text().slice(0, 200));
      });
      const shot = async (n) => {
        await page.waitForTimeout(500);
        await page.screenshot({
          path: path.join(dest, width + "-" + n + ".png"),
        });
      };
      const semantics = async () => {
        await page.waitForTimeout(1800);
        await page
          .locator("flt-semantics-placeholder")
          .evaluate((n) => n.click(), null, { timeout: 3500 });
        await page.waitForTimeout(800);
      };
      const dump = async () =>
        console.log(
          (
            await page.locator("flt-semantics").evaluateAll((ns) =>
              ns
                .map((n) =>
                  [
                    n.getAttribute("role"),
                    n.getAttribute("aria-label") || n.innerText.slice(0, 40),
                    n.getBoundingClientRect().toJSON(),
                  ].filter(Boolean),
                )
                .filter((r) => r.length > 1)
                .map((r) => [
                  ...r.slice(0, -1),
                  Math.floor(r.at(-1).x + r.at(-1).width / 2),
                  Math.floor(r.at(-1).y + r.at(-1).height / 2),
                ]),
            )
          ).slice(-35),
        );
      await page.goto("http://127.0.0.1:" + server.address().port);
      const tap = async (name) => {
        const target = page
          .getByRole("button", { name, exact: typeof name === "string" })
          .or(
            page.getByRole("checkbox", {
              name,
              exact: typeof name === "string",
            }),
          )
          .last();
        await target.tap({ timeout: 2200 });
        await page.waitForTimeout(460);
      };
      try {
        await semantics();
        await shot("welcome");
        await tap("Get started");
        await shot("name");
        await tap("Continue");
        for (const name of [
          "Drink water",
          "Morning walk",
          "Read a book",
          "Meditate",
          "Write a journal",
        ])
          await tap(name);
        await shot("picker");
        await tap("Start tracking (5)");
        await tap("Check in: Drink water");
        await tap("Check in: Read a book");
        await shot("today");
        await tap("Add habit");
        await shot("new");
        await tap("Mon");
        await tap("Wed");
        await tap("Fri");
        await tap(/^Start date/);
        await shot("schedule");
        await tap("Close");
        await tap("Calendar");
        await shot("calendar");
        await tap("Progress");
        await shot("progress");
        await tap("Profile");
        await shot("profile");
        await page.reload();
        await semantics();
        await shot("unlock");
        const field = page.getByRole("textbox").first();
        await field.tap({ timeout: 2700 });
        await page.keyboard.type("2468");
        await tap("Open Smallbloom");
        await shot("return");
        await page
          .getByRole("progressbar", { name: /2 of 5 habits done/ })
          .first()
          .waitFor({ timeout: 2800 });
        assert.deepEqual(errors, []);
        console.log(width + ": touch, restart & persistence OK");
      } catch (e) {
        await shot("error");
        await dump();
        throw e;
      }
      await ctx.close();
    }
  } finally {
    await browser.close();
    server.close();
  }
});
