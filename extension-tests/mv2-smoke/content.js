document.documentElement.dataset.gjMv2ContentScript = "loaded";

chrome.runtime.sendMessage({ type: "GJ_COMPAT_PING" }, (response) => {
  document.documentElement.dataset.gjMv2Messaging =
    response && response.ok ? "passed" : "failed";
});
