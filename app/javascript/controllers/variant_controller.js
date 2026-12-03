import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="variant"
// Вибір пам'яті й кольору на сторінці телефону: оновлює ціну,
// знижку, наявність і варіант, що додається в кошик (FR-3.4) —
// власний код (порожній каркас: bin/rails g stimulus variant).
export default class extends Controller {
  static targets = ["storage", "color", "colorName", "price", "oldPrice",
                    "discount", "stock", "input", "submit"]
  static values = { variants: Array, selected: Number }

  connect() {
    this.current = this.variantsValue.find(v => v.id === this.selectedValue) ||
                   this.variantsValue[0]
    this.render()
  }

  pickStorage({ currentTarget }) {
    const storage = Number(currentTarget.dataset.storage)
    this.current = this.find(storage, this.current.color) ||
                   this.firstWith(v => v.storage === storage)
    this.render()
  }

  pickColor({ currentTarget }) {
    const color = currentTarget.dataset.color
    this.current = this.find(this.current.storage, color) ||
                   this.firstWith(v => v.color === color)
    this.render()
  }

  find(storage, color) {
    return this.variantsValue.find(v => v.storage === storage && v.color === color)
  }

  // Серед підхожих варіантів перевага тому, що є на складі
  firstWith(test) {
    const list = this.variantsValue.filter(test)
    return list.find(v => v.stock > 0) || list[0]
  }

  render() {
    const v = this.current
    this.storageTargets.forEach(b => this.mark(b, Number(b.dataset.storage) === v.storage))
    this.colorTargets.forEach(b => {
      this.mark(b, b.dataset.color === v.color)
      const exists = this.variantsValue.some(x => x.color === b.dataset.color && x.storage === v.storage)
      b.classList.toggle("unavailable", !exists)
    })
    this.colorNameTarget.textContent = v.color
    this.priceTarget.textContent = v.price
    this.oldPriceTarget.textContent = v.oldPrice || ""
    this.oldPriceTarget.hidden = !v.oldPrice
    this.discountTarget.textContent = v.discount ? `−${v.discount} %` : ""
    this.discountTarget.hidden = !v.discount
    this.stockTarget.innerHTML = this.stockHtml(v.stock)
    this.inputTarget.value = v.id
    this.submitTarget.disabled = v.stock === 0

    // Посилання на сторінку з обраним варіантом можна скопіювати
    const url = new URL(window.location)
    url.searchParams.set("variant", v.id)
    history.replaceState(history.state, "", url)
  }

  mark(button, active) {
    button.classList.toggle("active", active)
    button.setAttribute("aria-pressed", active)
  }

  stockHtml(stock) {
    if (stock === 0) return '<span class="stock out"><i class="bi bi-x-circle"></i> Немає в наявності</span>'
    if (stock <= 3) return `<span class="stock low"><i class="bi bi-exclamation-circle"></i> Закінчується: ${stock} шт.</span>`
    return '<span class="stock in"><i class="bi bi-check-circle"></i> Є в наявності</span>'
  }
}
