import { Controller } from "@hotwired/stimulus"
import { loadAiSettings, postWithAiKey } from "ai_settings_store"
import { csrfToken } from "csrf"

// Keeper tool: paste scenario text, get suggested clues, add the ones you like as hidden clues.
export default class extends Controller {
  static targets = ["text", "button", "status", "results", "setup"]
  static values = { url: String, createUrl: String }

  connect() {
    const ready = Boolean(loadAiSettings().apiKey)
    this.setupTarget.hidden = ready
  }

  async suggest() {
    if (!loadAiSettings().apiKey) {
      this.setupTarget.hidden = false
      return
    }

    this.buttonTarget.disabled = true
    this.say("Reading the scenario…")
    this.resultsTarget.innerHTML = ""

    const result = await postWithAiKey(this.urlValue, { scenario_text: this.textTarget.value })
    this.buttonTarget.disabled = false

    if (!result.ok) {
      this.say(result.error || "Something went wrong.", true)
      return
    }

    this.say(result.clues.length ? `${result.clues.length} suggestions. Add the ones you want; they start hidden.` : "No clues found in that text.")
    if (result.scene_description) this.resultsTarget.appendChild(this.descriptionCard(result.scene_description))
    result.clues.forEach((clue) => this.resultsTarget.appendChild(this.clueCard(clue)))
  }

  descriptionCard(text) {
    const card = this.element.ownerDocument.createElement("div")
    card.className = "suggestion"
    card.append(this.el("div", "eyebrow", "Suggested scene description"), this.el("p", "handout", text))
    const button = this.el("button", "btn btn-sm btn-outline-secondary", "Copy description")
    button.type = "button"
    button.addEventListener("click", () => {
      navigator.clipboard?.writeText(text)
      button.textContent = "Copied — paste it in Edit scene"
    })
    card.append(button)
    return card
  }

  clueCard(clue) {
    const form = document.createElement("form")
    form.className = "suggestion"
    form.method = "post"
    form.action = this.createUrlValue

    const fields = { authenticity_token: csrfToken(), "clue[title]": clue.title, "clue[description]": clue.description, "clue[x_percent]": clue.x_percent, "clue[y_percent]": clue.y_percent }
    Object.entries(fields).forEach(([name, value]) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = name
      input.value = value
      form.append(input)
    })

    form.append(
      this.el("div", "eyebrow", `Suggested clue · at ${clue.x_percent}%, ${clue.y_percent}%`),
      this.el("h3", null, clue.title),
      this.el("p", "handout", clue.description),
    )
    const button = this.el("button", "btn btn-sm btn-primary", "Add as hidden clue")
    button.type = "submit"
    form.append(button)
    return form
  }

  el(tag, className, text) {
    const node = document.createElement(tag)
    if (className) node.className = className
    node.textContent = text
    return node
  }

  say(text, isError) {
    this.statusTarget.hidden = false
    this.statusTarget.textContent = text
    this.statusTarget.style.color = isError ? "var(--danger)" : "var(--muted)"
  }
}
