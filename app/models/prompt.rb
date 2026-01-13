class Prompt < ApplicationRecord
  validates :title, presence: true
  validates :content, presence: true
  validates :ai_tool, presence: true

  # スコープ
  scope :search_by_keyword, ->(keyword) {
    if keyword.present?
      where(
        "title LIKE ? OR content LIKE ? OR description LIKE ?",
        "%#{keyword}%",
        "%#{keyword}%",
        "%#{keyword}%"
      )
    else
      all
    end
  }

  scope :filter_by_ai_tool, ->(ai_tool) {
    if ai_tool.present?
      where(ai_tool: ai_tool)
    else
      all
    end
  }

  scope :filter_by_category, ->(category) {
    if category.present?
      where(category: category)
    else
      all
    end
  }

  # お気に入りフィルター用スコープ
  scope :filter_by_favorite, ->(favorite_only) {
    if favorite_only == "true" || favorite_only == true
      where(favorite: true)
    else
      all
    end
  }

  # お気に入り順のソート（お気に入りを上位に）
  scope :order_by_favorite, -> {
    order(favorite: :desc, updated_at: :desc)
  }

  # 定数
  AI_TOOLS = ['ChatGPT', 'Claude', 'Gemini', 'NotebookLM', 'Copilot', 'その他'].freeze

  # クラスメソッド
  def self.available_categories
    distinct.pluck(:category).compact.reject(&:blank?).sort
  end

  # インスタンスメソッド
  def toggle_favorite!
    update(favorite: !favorite)
  end

  # プレースホルダー検出メソッド
  def placeholders
    content.scan(/\{\{(.+?)\}\}/).flatten.uniq
  end

  # テンプレートかどうかを判定
  def template?
    placeholders.any?
  end
end
