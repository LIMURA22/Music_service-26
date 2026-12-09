import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "done"]

  submit(event) {
    event.preventDefault()
    this.formTarget.hidden = true
    this.doneTarget.hidden = false
  }
}
