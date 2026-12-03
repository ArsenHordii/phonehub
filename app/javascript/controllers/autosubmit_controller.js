import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="autosubmit"
// Надсилає форму одразу після зміни значення (сортування,
// фільтри адмін-панелі) — власний код.
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
