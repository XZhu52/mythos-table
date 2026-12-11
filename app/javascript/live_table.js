// Live table: pages subscribed to a campaign (turbo_stream_from @campaign) re-render
// themselves with morphing whenever something at the table changes. These hooks keep
// that from getting in anyone's way.

// Keep <details> sections and character cards open across a refresh
document.addEventListener("turbo:before-morph-attribute", (event) => {
  const { target, detail } = event
  if (detail.attributeName === "open" && detail.mutationType === "removed" && ["DETAILS", "DIALOG"].includes(target.tagName)) {
    event.preventDefault()
  }
})

// Leave a token alone while someone is dragging it
document.addEventListener("turbo:before-morph-element", (event) => {
  if (event.target.classList?.contains("dragging")) event.preventDefault()
})

// A field being typed in (other than the chat box, which is permanent)
function editingField() {
  const active = document.activeElement
  if (!active || !["INPUT", "TEXTAREA", "SELECT"].includes(active.tagName)) return null
  if (active.closest("#chat-form")) return null
  return active
}

document.addEventListener("turbo:before-render", (event) => {
  if (event.detail.renderMethod !== "morph") return

  // Following the table: if I was looking at the current scene and the Keeper moved
  // everyone to another one, go there instead of refreshing this page
  const before = document.getElementById("table-follow")
  const after = event.detail.newBody.querySelector("#table-follow")
  if (before && after) {
    const wasCurrent = before.dataset.sceneId === before.dataset.currentSceneId
    const nowCurrent = after.dataset.currentSceneId
    if (wasCurrent && nowCurrent && nowCurrent !== before.dataset.sceneId) {
      event.preventDefault()
      window.location.assign(before.dataset.sceneUrlTemplate.replace(":id", nowCurrent))
      return
    }
  }

  // Don't wipe out a half-written clue or character sheet: wait until they leave the field
  const field = editingField()
  if (field) {
    event.preventDefault()
    field.addEventListener("focusout", () => setTimeout(event.detail.resume, 50), { once: true })
  }
})
