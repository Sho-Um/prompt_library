import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "button"]
  static values = {
    successDuration: { type: Number, default: 2000 }
  }

  copy(event) {
    event.preventDefault()

    const text = this.sourceTarget.textContent || this.sourceTarget.value
    const button = this.buttonTarget
    const originalText = button.textContent

    // クリップボードにコピー
    navigator.clipboard.writeText(text).then(() => {
      // 成功時のフィードバック
      button.textContent = "コピーしました！"
      button.classList.add("bg-green-600")
      button.classList.remove("bg-dark-accent", "hover:bg-dark-accent-hover")

      // 一定時間後に元に戻す
      setTimeout(() => {
        button.textContent = originalText
        button.classList.remove("bg-green-600")
        button.classList.add("bg-dark-accent", "hover:bg-dark-accent-hover")
      }, this.successDurationValue)
    }).catch(err => {
      // エラー時のフィードバック
      console.error('コピーに失敗しました:', err)
      button.textContent = "コピー失敗"
      button.classList.add("bg-red-600")
      button.classList.remove("bg-dark-accent", "hover:bg-dark-accent-hover")

      setTimeout(() => {
        button.textContent = originalText
        button.classList.remove("bg-red-600")
        button.classList.add("bg-dark-accent", "hover:bg-dark-accent-hover")
      }, this.successDurationValue)
    })
  }
}
