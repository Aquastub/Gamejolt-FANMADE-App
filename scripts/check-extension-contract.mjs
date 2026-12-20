import { readFileSync } from "node:fs";

const contract = readFileSync(new URL("../extension-compat/README.md", import.meta.url), "utf8");
const required = [
  "Manifest V2",
  "Manifest V3 service workers",
  "Local CRX/ZIP installation",
  "Acceptance tests",
  "Security model"
];
const missing = required.filter((item) => !contract.includes(item));
if (missing.length) {
  console.error("Extension contract is missing:", missing.join(", "));
  process.exit(1);
}
console.log("Extension compatibility contract: OK");
