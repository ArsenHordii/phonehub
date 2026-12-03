import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="compare"
// Перемикач «Лише відмінності» в таблиці порівняння — власний код
// (порожній каркас: bin/rails g stimulus compare).
export default class extends Controller {
  static targets = ["same"]

  toggle({ target }) {
    this.sameTargets.forEach(row => row.hidden = target.checked)
  }
}
