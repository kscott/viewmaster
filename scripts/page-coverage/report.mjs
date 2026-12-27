// Adds up the counts the tests saved and prints, for each page script, its lines run and lines in all.
// A script no test ran counts as not run at all. Usage: node report.mjs <marked theme> <counts folder>
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import coverage from "istanbul-lib-coverage";
import instrument from "istanbul-lib-instrument";
import { pageScripts } from "./scripts.mjs";

const [theme, counts] = process.argv.slice(2);
const total = coverage.createCoverageMap({});

for (const name of pageScripts) {
  const marked = instrument.readInitialCoverage(readFileSync(join(theme, name), "utf8"));
  total.merge({ [marked.path]: marked.coverageData });
}

for (const file of readdirSync(counts)) {
  total.merge(JSON.parse(readFileSync(join(counts, file), "utf8")));
}

for (const file of total.files()) {
  const script = total.fileCoverageFor(file);
  const lines = script.toSummary().lines;
  console.log([file, lines.covered, lines.total, script.getUncoveredLines().join(",")].join("\t"));
}
