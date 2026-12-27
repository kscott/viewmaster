// Copies the theme's folder, with the page's own scripts marked so each line reports that it ran.
// Usage: node instrument.mjs <theme folder> <copy>
import { cpSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";
import instrument from "istanbul-lib-instrument";
import { pageScripts } from "./scripts.mjs";

const [theme, copy] = process.argv.slice(2).map((path) => resolve(path));
rmSync(copy, { recursive: true, force: true });
cpSync(theme, copy, { recursive: true });

for (const name of pageScripts) {
  // `self` is the page, or the worker that colors long files.
  const marker = instrument.createInstrumenter({
    esModules: false,
    coverageGlobalScope: "self",
    coverageGlobalScopeFunc: false,
  });
  const source = join(theme, name);
  writeFileSync(join(copy, name), marker.instrumentSync(readFileSync(source, "utf8"), source));
}
