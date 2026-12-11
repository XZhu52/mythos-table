// Rails' authenticity token, for requests we send with fetch
export function csrfToken() {
  return document.querySelector("meta[name='csrf-token']")?.content || ""
}
