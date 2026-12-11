import { Controller } from "@hotwired/stimulus"
import { csrfToken } from "csrf"

// Drag investigator tokens around the scene map.
// Drop inside the map to place/move a token; drop outside to take it back off the map.
// Everyone else's map catches up through the campaign's live refresh.
export default class extends Controller {
  static targets = ["surface", "tray", "token"]
  static values = { createUrl: String, destroyUrl: String }

  tokenTargetConnected(token) {
    if (token.dataset.draggable !== "true") return
    token.addEventListener("pointerdown", this.start)
  }

  tokenTargetDisconnected(token) {
    token.removeEventListener("pointerdown", this.start)
  }

  start = (event) => {
    if (event.button !== 0) return
    event.preventDefault()
    event.stopPropagation()

    const token = event.currentTarget
    const startX = event.clientX
    const startY = event.clientY
    let moved = false

    try { token.setPointerCapture(event.pointerId) } catch (_) {}

    const move = (e) => {
      if (!moved && Math.hypot(e.clientX - startX, e.clientY - startY) < 4) return
      moved = true
      token.classList.add("dragging")
      token.style.position = "fixed"
      token.style.left = `${e.clientX}px`
      token.style.top = `${e.clientY}px`
    }

    const end = (e) => {
      token.removeEventListener("pointermove", move)
      token.removeEventListener("pointerup", end)
      token.removeEventListener("pointercancel", end)
      token.classList.remove("dragging")
      token.style.position = ""

      // Stop the map from treating this as a "place a clue" click
      this.surfaceTarget.dataset.tokenDropAt = Date.now()

      if (!moved) {
        this.restore(token)
        return
      }

      const box = this.surfaceTarget.getBoundingClientRect()
      const inside = e.clientX >= box.left && e.clientX <= box.right && e.clientY >= box.top && e.clientY <= box.bottom

      if (inside) {
        const x = ((e.clientX - box.left) / box.width) * 100
        const y = ((e.clientY - box.top) / box.height) * 100
        this.placeOnMap(token, x, y)
        this.place(token, x, y)
      } else if (token.parentElement === this.surfaceTarget) {
        this.placeInTray(token)
        this.remove(token)
      } else {
        this.restore(token)
      }
    }

    token.addEventListener("pointermove", move)
    token.addEventListener("pointerup", end)
    token.addEventListener("pointercancel", end)
  }

  // Put a token back where it was before a cancelled drag
  restore(token) {
    if (token.parentElement === this.surfaceTarget) {
      token.style.left = token.dataset.left || token.style.left
      token.style.top = token.dataset.top || token.style.top
    } else {
      token.style.left = ""
      token.style.top = ""
    }
  }

  placeOnMap(token, x, y) {
    token.style.left = `${x}%`
    token.style.top = `${y}%`
    token.dataset.left = token.style.left
    token.dataset.top = token.style.top
    if (token.parentElement !== this.surfaceTarget) this.surfaceTarget.appendChild(token)
  }

  placeInTray(token) {
    token.style.left = ""
    token.style.top = ""
    delete token.dataset.left
    delete token.dataset.top
    this.trayTarget.appendChild(token)
  }

  async place(token, x, y) {
    const body = new FormData()
    body.append("token[member_id]", token.dataset.memberId)
    body.append("token[x_percent]", x.toFixed(1))
    body.append("token[y_percent]", y.toFixed(1))

    const response = await this.send("POST", this.createUrlValue, body)
    if (!response || !response.ok) return window.location.reload()

    const data = await response.json().catch(() => ({}))
    if (data.id) token.dataset.tokenId = data.id
  }

  async remove(token) {
    if (!token.dataset.tokenId) return

    const response = await this.send("DELETE", this.destroyUrlValue.replace(":id", token.dataset.tokenId))
    if (!response || !response.ok) return window.location.reload()

    token.dataset.tokenId = ""
  }

  send(method, url, body) {
    return fetch(url, {
      method,
      body,
      headers: { Accept: "application/json", "X-CSRF-Token": csrfToken() },
      credentials: "same-origin",
    }).catch(() => null)
  }
}
