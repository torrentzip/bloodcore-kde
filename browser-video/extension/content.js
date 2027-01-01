// Reports where the playing video is inside the browser window. No page content is read or sent.
let last = "", edge = null, timer = 0, beat = 0
addEventListener("mousemove", e => { edge = [e.screenX - screenX, e.clientX, e.screenY - screenY, e.clientY] }, { passive: true })

function find() {
  let best = null, area = 0
  for (const v of document.querySelectorAll("video")) {
    if (v.paused || v.ended || v.readyState < 2 || !v.videoWidth) continue
    const r = v.getBoundingClientRect(), a = r.width * r.height
    if (r.width >= 200 && r.height >= 110 && a > area) { best = v; area = a }
  }
  return best
}
function state() {
  const v = document.hidden || document.pictureInPictureElement ? null : find()
  if (!v) return { live: false }
  const r = v.getBoundingClientRect()
  // the picture itself, without the bars inside the element
  const k = Math.min(r.width / v.videoWidth, r.height / v.videoHeight)
  const fit = getComputedStyle(v).objectFit === "contain"
  const w = fit ? v.videoWidth * k : r.width, h = fit ? v.videoHeight * k : r.height
  const x = r.left + (r.width - w) / 2, y = r.top + (r.height - h) / 2
  const seenW = Math.min(innerWidth, x + w) - Math.max(0, x), seenH = Math.min(innerHeight, y + h) - Math.max(0, y)
  if (seenW < w * .9 || seenH < h * .9) return { live: false }
  return { live: true, title: document.title, x, y, w, h, iw: innerWidth, ih: innerHeight, dpr: devicePixelRatio, edge }
}
function send() {
  const s = state(), j = JSON.stringify(s)
  if (j !== last || (s.live && ++beat % 6 === 0)) { last = j; try { chrome.runtime.sendMessage(s) } catch (e) { clearInterval(timer) } }
  if (!s.live && !find()) { clearInterval(timer); timer = 0 }
}
function wake() { send(); if (!timer) timer = setInterval(send, 500) }
for (const e of ["playing", "pause", "ended", "emptied"]) document.addEventListener(e, wake, true)
document.addEventListener("visibilitychange", wake)
addEventListener("pagehide", () => { try { chrome.runtime.sendMessage({ live: false }) } catch (e) {} })
if (find()) wake()
