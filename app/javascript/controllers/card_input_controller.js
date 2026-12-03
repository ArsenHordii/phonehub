import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="card-input"
// Форма демо-оплати: маска номера картки й строку дії,
// визначення платіжної системи, попередня перевірка за
// алгоритмом Луна та «жива» картка-прев'ю (FR-4.8) — власний
// код (порожній каркас: bin/rails g stimulus card_input).
// Остаточна перевірка виконується на сервері (PaymentForm).
export default class extends Controller {
  static targets = ["number", "expiry", "cvv", "holder",
                    "previewNumber", "previewExpiry", "previewHolder", "brand"]

  formatNumber() {
    const digits = this.numberTarget.value.replace(/\D/g, "").slice(0, 19)
    this.numberTarget.value = digits.replace(/(\d{4})(?=\d)/g, "$1 ")
    this.previewNumberTarget.textContent =
      (digits + "•".repeat(Math.max(16 - digits.length, 0))).replace(/(.{4})(?=.)/g, "$1 ")
    this.brandTarget.textContent = this.brand(digits)
    const complete = digits.length >= 13
    this.numberTarget.classList.toggle("is-valid", complete && this.luhn(digits))
    this.numberTarget.classList.toggle("is-invalid", complete && !this.luhn(digits))
  }

  formatExpiry(event) {
    let digits = this.expiryTarget.value.replace(/\D/g, "").slice(0, 4)
    if (event.inputType !== "deleteContentBackward" && digits.length >= 2) {
      digits = `${digits.slice(0, 2)}/${digits.slice(2)}`
    }
    this.expiryTarget.value = digits
    this.previewExpiryTarget.textContent = digits || "ММ/РР"
  }

  formatCvv() {
    this.cvvTarget.value = this.cvvTarget.value.replace(/\D/g, "").slice(0, 3)
  }

  formatHolder() {
    this.holderTarget.value = this.holderTarget.value.toUpperCase()
    this.previewHolderTarget.textContent = this.holderTarget.value || "ІМ'Я ВЛАСНИКА"
  }

  brand(digits) {
    if (/^4/.test(digits)) return "VISA"
    if (/^(5[1-5]|2[2-7])/.test(digits)) return "Mastercard"
    return ""
  }

  luhn(digits) {
    let sum = 0
    digits.split("").reverse().forEach((ch, i) => {
      let d = Number(ch)
      if (i % 2 === 1) { d *= 2; if (d > 9) d -= 9 }
      sum += d
    })
    return sum % 10 === 0
  }
}
