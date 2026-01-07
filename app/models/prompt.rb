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

  # 定数
  AI_TOOLS = ['ChatGPT', 'Claude', 'Gemini', 'NotebookLM', 'Copilot', 'その他'].freeze

  # クラスメソッド
  def self.available_categories
    distinct.pluck(:category).compact.sort
  end
end
