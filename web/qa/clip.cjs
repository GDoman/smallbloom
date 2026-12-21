const { createServer } = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const { execFileSync } = require("node:child_process");
const { chromium } = require("playwright");

(async () => {
  const root = path.resolve("site");
  const dest = path.resolve("qa-output");
  fs.mkdirSync(dest, { recursive: true });
  const frames = fs.mkdtempSync(path.join(dest, "frames-"));
  const server = createServer((req, res) => {
    const file = path.resolve(
      root,
      "." + (req.url === "/" ? "/index.html" : req.url),
    );
    if (!file.startsWith(root + path.sep) || !fs.existsSync(file)) {
      res.writeHead(404);
      res.end();
      return;
    }
    const mime = {
      ".html": "text/html",
      ".css": "text/css",
      ".js": "application/javascript",
      ".webp": "image/webp",
      ".svg": "image/svg+xml",
      ".ttf": "font/ttf",
    };
    res.writeHead(200, {
      "Content-Type": mime[path.extname(file)] || "application/octet-stream",
    });
    fs.createReadStream(file).pipe(res);
  });
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  let browser;
  try {
    browser = await chromium.launch({
      executablePath: process.env.CHROMIUM || undefined,
      args: ["--no-sandbox", "--disable-gpu"],
    });
    const page = await browser.newPage({
      viewport: { width: 1280, height: 800 },
    });
    await page.goto("http://127.0.0.1:" + server.address().port);
    await page.evaluate(() => document.fonts.ready);
    await page.waitForTimeout(300);
    await page.evaluate(() => {
      const dot = document.createElement("span");
      Object.assign(dot.style, {
        position: "fixed",
        width: "18px",
        height: "18px",
        top: "0",
        left: "0",
        pointerEvents: "none",
        zIndex: "1000",
        border: "2px solid #fff9f3",
        borderRadius: "50%",
        background: "#933653",
        boxShadow: "0 2px 6px #44182f80",
        opacity: "0",
        transition: "opacity 160ms ease",
        transform: "translate(-50%,-50%)",
      });
      document.body.append(dot);
      const points = new WeakSet();
      const register = (parent) => {
        if (points.has(parent)) return;
        points.add(parent);
        parent.append(dot);
      };
      document.addEventListener(
        "pointermove",
        (e) => {
          const target =
            document.querySelector("dialog[open]") || document.body;
          if (!target.contains(dot) || dot.parentElement !== target) {
            points.delete(target);
            register(target);
          }
          dot.style.opacity = "1";
          dot.style.top = e.clientY + "px";
          dot.style.left = e.clientX + "px";
        },
        { capture: true },
      );
      document.addEventListener("pointerdown", () =>
        dot.animate(
          [
            { transform: "translate(-50%,-50%) scale(1)" },
            { transform: "translate(-50%,-50%) scale(.6)" },
            { transform: "translate(-50%,-50%) scale(1)" },
          ],
          { duration: 225 },
        ),
      );
    });
    let keep = true;
    const list = [];
    const start = Date.now();
    const gather = (async () => {
      while (keep) {
        const name = "frame-" + String(list.length).padStart(4, "0") + ".jpg";
        await page.screenshot({
          path: path.join(frames, name),
          quality: 78,
          timeout: 9000,
        });
        list.push({ name, time: Date.now() - start });
        await new Promise((r) => setTimeout(r, 19));
      }
    })();
    await page.waitForTimeout(1100);
    await page.mouse.move(735, 210, { steps: 10 });
    await page.mouse.move(1000, 395, { steps: 20 });
    await page.waitForTimeout(590);
    await page.locator(".hero [data-platform=iOS]").click();
    await page.waitForTimeout(650);
    await page
      .getByRole("button", { name: "Drink water", exact: true })
      .click();
    await page.waitForTimeout(540);
    await page
      .getByRole("button", { name: "Read a little", exact: true })
      .click();
    await page.waitForTimeout(700);
    await page.getByRole("link", { name: /Continue demo on the page/ }).click();
    await page.waitForTimeout(1050);
    await page
      .getByRole("button", { name: "Wed, Mar 18", exact: true })
      .click();
    await page.waitForTimeout(590);
    await page
      .getByRole("button", { name: "Thu, Mar 19, sample today", exact: true })
      .click();
    await page.waitForTimeout(840);
    keep = false;
    await gather;
    const ff =
      list
        .map(
          (f, i) =>
            `file '${f.name}'\nduration ${i + 1 < list.length ? (list[i + 1].time - f.time) / 1000 : 0.35}\n`,
        )
        .join("") + `file '${list.at(-1).name}'\n`;
    const concat = path.join(frames, "concat.txt");
    fs.writeFileSync(concat, ff);
    execFileSync(
      "ffmpeg",
      [
        "-y",
        "-hide_banner",
        "-loglevel",
        "error",
        "-f",
        "concat",
        "-safe",
        "0",
        "-i",
        concat,
        "-vf",
        "fps=24",
        "-pix_fmt",
        "yuv420p",
        "-c:v",
        "libx264",
        "-preset",
        "fast",
        "-crf",
        "23",
        "-movflags",
        "+faststart",
        path.join(dest, "Smallbloom-web-demo.mp4"),
      ],
      { stdio: "inherit" },
    );
    console.log(
      "Recorded " + list.length + " frames from the live local page.",
    );
  } finally {
    if (browser) await browser.close();
    server.close();
  }
})().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
