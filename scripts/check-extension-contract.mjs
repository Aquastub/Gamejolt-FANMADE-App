import { readFileSync, existsSync } from "node:fs";

const read = (path) => readFileSync(new URL("../" + path, import.meta.url), "utf8");
const requiredContractText = [
  "Manifest V2",
  "Manifest V3",
  "Local CRX installation",
  "Acceptance tests",
  "Security model"
];
const contract = read("extension-compat/README.md");
const missing = requiredContractText.filter((item) => !contract.includes(item));
if (missing.length) {
  throw new Error("Extension contract is missing: " + missing.join(", "));
}

for (const [version, folder] of [[2, "mv2-smoke"], [3, "mv3-smoke"]]) {
  const root = "extension-tests/" + folder + "/";
  const manifest = JSON.parse(read(root + "manifest.json"));
  if (manifest.manifest_version !== version) {
    throw new Error(folder + " has the wrong manifest_version");
  }
  for (const file of ["content.js", "popup.html", "popup.js"]) {
    if (!existsSync(new URL("../" + root + file, import.meta.url))) {
      throw new Error("Missing " + root + file);
    }
  }
  const backgroundFile = version === 3 ? "service-worker.js" : "background.js";
  if (!existsSync(new URL("../" + root + backgroundFile, import.meta.url))) {
    throw new Error("Missing " + root + backgroundFile);
  }
  const hosts = [
    ...(manifest.host_permissions || []),
    ...(manifest.permissions || []).filter((p) => typeof p === "string" && p.includes("://"))
  ];
  if (hosts.some((host) => /google\./i.test(host))) {
    throw new Error(folder + " must not request Google host permissions");
  }
}

const args = read("config/args.gn");
for (const setting of [
  'proprietary_codecs = false',
  'ffmpeg_branding = "Chromium"',
  'enable_reporting = false',
  'disable_fieldtrial_testing_config = true'
]) {
  if (!args.includes(setting)) throw new Error("Missing privacy build setting: " + setting);
}

const privacyPatch = read("project-patches/0001-disable-google-component-updater-and-drm-preprovisioning.patch");
for (const marker of [
  "kDisableComponentUpdate",
  "FEATURE_DISABLED_BY_DEFAULT",
  "-  key_system_uuid_map_[kWidevineKeySystem]"
]) {
  if (!privacyPatch.includes(marker)) throw new Error("Privacy patch missing: " + marker);
}

console.log("Extension fixtures and privacy build configuration: OK");
