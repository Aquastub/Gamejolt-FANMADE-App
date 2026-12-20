const result = document.getElementById("result");

chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
  chrome.storage.local.get(["compatibilityTest", "installedAt"], (data) => {
    const tab = tabs && tabs[0];
    result.textContent = [
      "runtime: " + chrome.runtime.id,
      "storage: " + (data.compatibilityTest || "missing"),
      "active tab: " + (tab ? tab.url : "none")
    ].join("\n");
  });
});
