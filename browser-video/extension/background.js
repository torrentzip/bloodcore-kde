// Passes the playing tab's video position to the local helper. Nothing goes online.
let port = null, owner = null
function post(m) {
  if (!port) {
    port = chrome.runtime.connectNative("org.mactheme.noir_pip")
    port.onDisconnect.addListener(() => { void chrome.runtime.lastError; port = null })
  }
  port.postMessage(m)
}
chrome.runtime.onMessage.addListener((m, from) => {
  const id = from.tab && from.tab.id
  if (!m.live) { if (id === owner) { owner = null; post({ live: false }) } return }
  chrome.tabs.getZoom(id).then(z => { owner = id; post({ ...m, zoom: z }) }).catch(() => {})
})
chrome.tabs.onRemoved.addListener(id => { if (id === owner) { owner = null; post({ live: false }) } })
