import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="checkout"
// Оформлення замовлення: ховає адресу для самовивозу та
// перераховує вартість доставки й суму до сплати (FR-4.6) —
// власний код (порожній каркас: bin/rails g stimulus checkout).
// Вартість доставки для кожного способу розраховує сервер
// (Order.delivery_cost_for) і передає в data-атрибуті.
export default class extends Controller {
  static targets = ["address", "pickupNote", "deliveryCost", "total"]
  static values = { itemsTotal: Number, costs: Object }

  connect() {
    this.update()
  }

  update() {
    const checked = this.element.querySelector("input[name='order[delivery_method]']:checked")
    if (!checked) return
    const pickup = checked.value === "pickup"
    this.addressTarget.hidden = pickup
    this.pickupNoteTarget.hidden = !pickup

    const cost = this.costsValue[checked.value] ?? 0
    this.deliveryCostTarget.textContent = cost === 0 ? "безкоштовно" : this.uah(cost)
    this.totalTarget.textContent = this.uah(this.itemsTotalValue + cost)
  }

  // «13 149 грн», як у хелпері uah на сервері
  uah(amount) {
    return `${amount.toString().replace(/\B(?=(\d{3})+(?!\d))/g, " ")} грн`
  }
}
