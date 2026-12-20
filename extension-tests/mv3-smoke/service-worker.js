chrome.runtime.onInstalled.addListener(() => {
  chrome.storage.local.set({
    compatibilityTest: "installed",
    installedAt: Date.now()
  });
});

chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
  if (message && message.type === "GJ_COMPAT_PING") {
    chrome.storage.local.set({ lastContentPingAt: Date.now() });
    sendResponse({ ok: true, runtimeId: chrome.runtime.id });
  }
  return true;
});
