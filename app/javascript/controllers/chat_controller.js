import { Controller } from "@hotwired/stimulus"
import { csrfToken } from "csrf"

// Table talk: sends messages without reloading the page and keeps the newest one in view.
// New lines (mine and everyone else's) arrive through the Turbo Stream broadcast.
export default class extends Controller {
  static targets = ["scroll", "input", "error", "line"]

  connect() {
    this.scrollToBottom()
  }

  lineTargetConnected() {
    this.element.querySelector(".chat-empty")?.remove()
    this.scrollToBottom()
  }

  async send(event) {
    event.preventDefault()
    const form = event.target
    const body = this.inputTarget.value.trim()
    if (!body) return

    const formData = new FormData(form)
    this.errorTarget.hidden = true
    this.inputTarget.value = ""

    const response = await fetch(form.action, {
      method: "POST",
      body: formData,
      headers: { Accept: "application/json", "X-CSRF-Token": csrfToken() },
      credentials: "same-origin",
    }).catch(() => null)

    if (!response || !response.ok) {
      const data = response ? await response.json().catch(() => ({})) : {}
      this.errorTarget.textContent = data.error || "Couldn't send that. Check your connection."
      this.errorTarget.hidden = false
      this.inputTarget.value = body
    }

    this.inputTarget.focus()
  }

  scrollToBottom() {
    if (this.hasScrollTarget) this.scrollTarget.scrollTop = this.scrollTarget.scrollHeight
  }
}
