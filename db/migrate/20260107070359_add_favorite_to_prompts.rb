class AddFavoriteToPrompts < ActiveRecord::Migration[7.2]
  def change
    add_column :prompts, :favorite, :boolean, default: false, null: false
    add_index :prompts, :favorite
  end
end
