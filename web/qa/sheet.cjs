const { chromium } = require("playwright");
const fs = require("node:fs");
const path = require("node:path");

(async () => {
  const folder = path.resolve("qa-output");
  const browser = await chromium.launch({
    executablePath: process.env.CHROMIUM || undefined,
    args: ["--no-sandbox", "--disable-gpu"],
  });
  try {
    const page = await browser.newPage({
      viewport: { width: 1510, height: 1760 },
    });
    const file = (target) =>
      fs
        .readFileSync(path.join(folder, "mallow-" + target + ".png"))
        .toString("base64");
    const font = fs
      .readFileSync("site/assets/PlusJakartaSans.ttf")
      .toString("base64");
    const panel = (name, label, cls = "") =>
      `<figure class="${cls}"><figcaption>${label}</figcaption><img src="data:image/png;base64,${file(name)}"></figure>`;
    await page.setContent(`<!doctype html><meta charset="utf-8"><style>
    @font-face{font-family:Jakarta;src:url(data:font/ttf;base64,${font});font-weight:200 800}
    *{box-sizing:border-box}body{margin:0;padding:36px 40px 42px;font:700 18px Jakarta,Arial;background:#f9eee7;color:#372523}
    header{display:flex;justify-content:space-between;align-items:center;margin-bottom:27px}
    h1{font-size:52px;line-height:1;margin:0;font-weight:800;letter-spacing:-.08em}
    h1 span{color:#bd456a}header p{font-size:14px;color:#8a3c56;margin:0}
    main{display:grid;grid-template-columns:1040px 370px;gap:23px 20px;align-items:start}
    figure{margin:0;min-width:0}figcaption{font-size:14px;letter-spacing:.065em;margin:0 0 11px 3px;color:#8a3c56}
    img{display:block;width:100%;height:auto;border-radius:20px;box-shadow:0 5px 25px #73352614,0 0 0 1px #81362b17}
    </style><header><h1>smallbloom<span>.</span></h1><p>LOCAL PRODUCT SITE &nbsp; / &nbsp; DESKTOP + MOBILE</p></header>
    <main>
     ${panel("1440-hero", "01 &nbsp; / &nbsp; DESKTOP HERO")}
     ${panel("390-hero", "02 &nbsp; / &nbsp; MOBILE HERO")}
     ${panel("1440-demo", "03 &nbsp; / &nbsp; INTERACTIVE HABIT TRACKER")}
     ${panel("390-preview", "04 &nbsp; / &nbsp; MOBILE INSTALL PREVIEW")}
    </main>`);
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: "docs/Smallbloom-web.png", fullPage: true });
  } finally {
    await browser.close();
  }
})().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
