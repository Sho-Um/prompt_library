import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "modal", "form", "copyButton"]

  connect() {
    this.inputs = {}
  }

  open() {
    const content = this.sourceTarget.textContent.trim()

    // プレースホルダー検出
    const matches = content.match(/\{\{(.+?)\}\}/g)

    if (!matches || matches.length === 0) {
      // プレースホルダーがない場合は通常のコピー
      this.copyDirectly(content)
      return
    }

    // プレースホルダー名を抽出（重複削除）
    const placeholders = [...new Set(matches.map(m => m.replace(/\{\{|\}\}/g, '')))]

    // 入力フォームを生成
    this.buildForm(placeholders)

    // モーダルを表示
    this.modalTarget.classList.remove('hidden')
  }

  close(event) {
    // 背景クリック時のみ閉じる（モーダルコンテンツ内のクリックは無視）
    if (event && event.target.closest('[data-template-target="content"]')) {
      return
    }

    this.modalTarget.classList.add('hidden')
    this.formTarget.innerHTML = ''
    this.inputs = {}
  }

  copy() {
    const content = this.sourceTarget.textContent.trim()
    let result = content

    // 各プレースホルダーを入力値で置換
    Object.keys(this.inputs).forEach(placeholder => {
      const value = this.inputs[placeholder].value || ''
      const regex = new RegExp(`\\{\\{${this.escapeRegex(placeholder)}\\}\\}`, 'g')
      result = result.replace(regex, value)
    })

    // クリップボードにコピー
    navigator.clipboard.writeText(result)
      .then(() => {
        this.showFeedback('コピーしました！', 'success')
        setTimeout(() => {
          this.close()
        }, 500)
      })
      .catch(err => {
        console.error('コピーに失敗しました:', err)
        this.showFeedback('コピーに失敗しました', 'error')
      })
  }

  copyDirectly(text) {
    navigator.clipboard.writeText(text)
      .then(() => {
        this.showFeedback('コピーしました！', 'success')
      })
      .catch(err => {
        console.error('コピーに失敗しました:', err)
        this.showFeedback('コピーに失敗しました', 'error')
      })
  }

  buildForm(placeholders) {
    const fragment = document.createDocumentFragment()

    placeholders.forEach(placeholder => {
      const fieldDiv = document.createElement('div')
      fieldDiv.className = 'template-field'

      const label = document.createElement('label')
      label.textContent = placeholder
      label.className = 'block text-sm font-medium text-dark-text-muted mb-2'

      const textarea = document.createElement('textarea')
      textarea.className = 'w-full px-3 py-2 bg-dark-bg border border-dark-border rounded-xl text-dark-text focus:outline-none focus:ring-2 focus:ring-dark-accent resize-y'
      textarea.rows = 3
      textarea.placeholder = `${placeholder}を入力してください`

      this.inputs[placeholder] = textarea

      fieldDiv.appendChild(label)
      fieldDiv.appendChild(textarea)
      fragment.appendChild(fieldDiv)
    })

    this.formTarget.appendChild(fragment)
  }

  showFeedback(message, type) {
    // コピーボタンのフィードバック表示
    if (this.hasCopyButtonTarget) {
      const originalText = this.copyButtonTarget.textContent
      const originalClass = this.copyButtonTarget.className

      this.copyButtonTarget.textContent = message

      if (type === 'success') {
        this.copyButtonTarget.className = originalClass.replace('bg-dark-accent', 'bg-green-600')
      } else {
        this.copyButtonTarget.className = originalClass.replace('bg-dark-accent', 'bg-red-600')
      }

      setTimeout(() => {
        this.copyButtonTarget.textContent = originalText
        this.copyButtonTarget.className = originalClass
      }, 2000)
    }
  }

  escapeRegex(string) {
    return string.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
  }
}
