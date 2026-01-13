import { Controller } from "@hotwired/stimulus"

// ハンバーガーメニューの開閉を制御
export default class extends Controller {
  static targets = ["menu"]

  toggle() {
    this.menuTarget.classList.toggle("hidden")
  }

  close() {
    this.menuTarget.classList.add("hidden")
  }

  // 外側クリックで閉じる
  closeOnClickOutside(event) {
    if (!this.element.contains(event.target)) {
      this.close()
    }
  }

  connect() {
    // 外側クリックのイベントリスナーを追加
    this.boundCloseOnClickOutside = this.closeOnClickOutside.bind(this)
    document.addEventListener("click", this.boundCloseOnClickOutside)
  }

  disconnect() {
    // クリーンアップ
    document.removeEventListener("click", this.boundCloseOnClickOutside)
  }
}
