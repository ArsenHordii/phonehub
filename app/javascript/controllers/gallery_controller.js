import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="gallery"
// Перемикання великого фото за кліком на мініатюру — власний код
// (порожній каркас: bin/rails g stimulus gallery).
export default class extends Controller {
  static targets = ["main", "thumb"]

  show({ currentTarget, params }) {
    this.mainTarget.src = params.url
    this.thumbTargets.forEach(t => t.classList.toggle("active", t === currentTarget))
  }
}
