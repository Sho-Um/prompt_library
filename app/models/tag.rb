class Tag < ApplicationRecord
  # Associations
  has_many :prompt_tags, dependent: :destroy
  has_many :prompts, through: :prompt_tags

  # Validations
  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :name, length: { maximum: 50 }

  # Normalization
  before_validation :normalize_name

  # Scopes
  scope :ordered_by_name, -> { order(:name) }

  private

  def normalize_name
    self.name = name.strip.downcase if name.present?
  end
end
