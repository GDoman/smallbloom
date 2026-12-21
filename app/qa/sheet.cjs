const { chromium } = require("playwright");
const fs = require("node:fs");
const path = require("node:path");
(async () => {
  const root = path.resolve(process.env.QA_DIR || "build/screens");
  const browser = await chromium.launch({
    executablePath: process.env.CHROMIUM || undefined,
    args: ["--disable-gpu", "--no-sandbox"],
  });
  try {
    const page = await browser.newPage({
      viewport: { width: 1371, height: 2065 },
    });
    const isPublic =
      fs.existsSync(path.join(root, "393-profile.png")) &&
      !fs.existsSync(path.join(root, "393-unlock.png"));
    const labels = isPublic
      ? [
          ["welcome", "01   /   Welcome"],
          ["today", "02   /   Today"],
          ["schedule", "03   /   Schedule"],
          ["calendar", "04   /   Calendar"],
          ["progress", "05   /   Progress"],
          ["profile", "06   /   Sample profile"],
        ]
      : [
          ["welcome", "01   /   Welcome"],
          ["picker", "02   /   Starter habits"],
          ["today", "03   /   Today"],
          ["schedule", "04   /   Schedule"],
          ["progress", "05   /   Progress"],
          ["unlock", "06   /   Welcome back"],
        ];
    const screens = labels
      .map(
        ([key, label]) =>
          "<section><p>" +
          label +
          '</p><img src="data:image/png;base64,' +
          fs
            .readFileSync(path.join(root, "393-" + key + ".png"))
            .toString("base64") +
          '"></section>',
      )
      .join("");
    const font = fs
      .readFileSync("assets/fonts/PlusJakartaSans.ttf")
      .toString("base64");
    await page.setContent(
      `<!doctype html><meta charset=utf-8><style>@font-face{font-family:Jakarta;src:url(data:font/ttf;base64,${font})}*{box-sizing:border-box}body{margin:0;padding:40px 58px;font-family:Jakarta;background:#f7ebe4;color:#2b2321}header{display:flex;align-items:center;justify-content:space-between;margin-bottom:25px}h1{font-size:52px;letter-spacing:-2px;margin:0;font-weight:800}small{font-size:19px;color:#75434e;font-weight:650}main{display:grid;grid-template-columns:repeat(3,393px);gap:30px 38px}p{font-size:20px;letter-spacing:-.3px;font-weight:750;color:#91334d;margin:0 0 15px 3px}img{border-radius:29px;display:block;box-shadow:0 8px 26px #63201410,0 0 0 1px #68403214}</style><header><h1>smallbloom<span style="color:#d85a78">.</span></h1><small>Flutter Web &nbsp; / &nbsp; 393 × 852 &nbsp; / &nbsp; local demo</small></header><main>${screens}</main>`,
    );
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({
      path: path.join(root, "Smallbloom.png"),
      fullPage: true,
    });
  } finally {
    await browser.close();
  }
})();
