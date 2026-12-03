import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="nested-form"
// Додавання й видалення рядків варіантів у формі телефону
// (accepts_nested_attributes_for) — власний код (порожній
// каркас: bin/rails g stimulus nested_form).
export default class extends Controller {
  static targets = ["template", "list", "item", "destroy"]

  add() {
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, Date.now().toString())
    this.listTarget.insertAdjacentHTML("beforeend", html)
  }

  // Новий рядок прибирається з DOM, збережений — позначається _destroy
  remove(event) {
    const item = event.target.closest("[data-nested-form-target='item']")
    const destroy = item.querySelector("[data-nested-form-target='destroy']")
    if (item.querySelector("input[name$='[id]']")) {
      destroy.value = "1"
      item.hidden = true
    } else {
      item.remove()
    }
  }
}
