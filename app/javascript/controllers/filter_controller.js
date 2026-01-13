import { Controller } from "@hotwired/stimulus"

// フィルターパネルの開閉を制御
export default class extends Controller {
  static targets = ["panel", "icon"]

  toggle() {
    this.panelTarget.classList.toggle("hidden")
    this.iconTarget.classList.toggle("rotate-180")
  }

  // モバイルでは初期状態を閉じる
  connect() {
    if (window.innerWidth < 640) {
      this.panelTarget.classList.add("hidden")
    }
  }
}
