# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# サンプルプロンプトデータ
Prompt.find_or_create_by!(title: "コード説明用プロンプト") do |prompt|
  prompt.content = "以下のコードを初心者にもわかりやすく説明してください。\n\n```\n[コードをここに貼り付け]\n```"
  prompt.ai_tool = "ChatGPT"
  prompt.category = "プログラミング"
  prompt.description = "コードの詳細な説明を得るためのプロンプト"
end

Prompt.find_or_create_by!(title: "長文要約プロンプト") do |prompt|
  prompt.content = "以下の文章を3つのポイントに要約してください：\n\n[文章をここに貼り付け]"
  prompt.ai_tool = "Claude"
  prompt.category = "文章作成"
  prompt.description = "長い文章を簡潔にまとめる"
end

Prompt.find_or_create_by!(title: "ブレインストーミング用") do |prompt|
  prompt.content = "[テーマ]について、創造的なアイデアを10個出してください。実現可能性は問いません。"
  prompt.ai_tool = "Gemini"
  prompt.category = "アイデア出し"
  prompt.description = "新しいアイデアを生み出すためのプロンプト"
end

Prompt.find_or_create_by!(title: "ソース分析プロンプト") do |prompt|
  prompt.content = "以下の情報源について、信頼性と偏りを分析してください：\n\n[URL または文章]"
  prompt.ai_tool = "NotebookLM"
  prompt.category = "リサーチ"
  prompt.description = "情報の信頼性を評価する"
end

# テンプレート機能のサンプル
Prompt.find_or_create_by!(title: "コードレビュー用テンプレート") do |prompt|
  prompt.content = "以下の{{言語}}のコードをレビューしてください。\n特に{{観点}}に注目して指摘をお願いします。\n\nコード:\n{{コード}}"
  prompt.ai_tool = "Claude"
  prompt.category = "プログラミング"
  prompt.description = "様々な言語のコードレビューに使えるテンプレート"
end

Prompt.find_or_create_by!(title: "翻訳用テンプレート") do |prompt|
  prompt.content = "以下の{{元言語}}を{{翻訳先言語}}に翻訳してください。\n翻訳のトーンは{{トーン}}でお願いします。\n\n{{テキスト}}"
  prompt.ai_tool = "ChatGPT"
  prompt.category = "文章作成"
  prompt.description = "柔軟な翻訳に使えるテンプレート"
end

Prompt.find_or_create_by!(title: "ブログ記事作成テンプレート") do |prompt|
  prompt.content = "{{トピック}}に関する{{ターゲット読者}}向けのブログ記事を書いてください。\n\n要件:\n- 文字数: {{文字数}}文字程度\n- トーン: {{トーン}}\n- 含めるキーワード: {{キーワード}}"
  prompt.ai_tool = "Gemini"
  prompt.category = "文章作成"
  prompt.description = "ブログ記事を効率的に作成するテンプレート"
end
