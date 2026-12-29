// Builds the hosted version of the prototype: node app/prototype/build-site.mjs <output folder, e.g. app/build/web>
// Writes index.html (njia.html plus title, icons, manifest, offline support) and copies app/prototype/site/.
import { cpSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const out = process.argv[2];
if (!out) throw new Error("Output folder missing");

let html = readFileSync(join(here, "njia.html"), "utf8");
const swap = (from, to) => {
  if (html.split(from).length !== 2) throw new Error("Expected exactly once: " + from);
  html = html.replace(from, () => to);
};

swap("<title>Njia Cockpit</title>", `<title>Njia Careers</title>
<link rel="icon" type="image/png" href="/favicon.png">
<link rel="manifest" href="/manifest.webmanifest">
<link rel="apple-touch-icon" href="/icons/apple-touch-icon.png">
<meta name="apple-mobile-web-app-title" content="Njia">
<meta name="theme-color" content="#F2F4F3" media="(prefers-color-scheme: light)">
<meta name="theme-color" content="#0D1716" media="(prefers-color-scheme: dark)">
<meta name="robots" content="noindex">`);
swap(`<button class="btn sec" type="button" data-a="authopen" data-arg="in">I have an account</button>`,
  `<a class="btn sec" href="/app/">I have an account</a>`);
swap("</body>", `<script>if("serviceWorker" in navigator)addEventListener("load",()=>navigator.serviceWorker.register("/sw.js").catch(()=>{}))</script>
</body>`);

writeFileSync(join(out, "index.html"), html);
cpSync(join(here, "site"), out, { recursive: true });
console.log("Site written to " + out);
