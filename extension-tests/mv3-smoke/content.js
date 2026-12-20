document.documentElement.dataset.gjMv3ContentScript = "loaded";

chrome.runtime.sendMessage({ type: "GJ_COMPAT_PING" }, (response) => {
  document.documentElement.dataset.gjMv3Messaging =
    response && response.ok ? "passed" : "failed";
});
