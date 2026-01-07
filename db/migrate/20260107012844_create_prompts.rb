class CreatePrompts < ActiveRecord::Migration[7.2]
  def change
    create_table :prompts do |t|
      t.string :title
      t.text :content
      t.string :ai_tool
      t.string :category
      t.text :description

      t.timestamps
    end
  end
end
