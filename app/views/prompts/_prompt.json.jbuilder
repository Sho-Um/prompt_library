json.extract! prompt, :id, :title, :content, :ai_tool, :category, :description, :created_at, :updated_at
json.url prompt_url(prompt, format: :json)
