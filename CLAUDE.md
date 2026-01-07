# プロンプトライブラリ 開発ガイド

このドキュメントは、本プロジェクトの開発を効率的に進めるための開発ルール、よく使うコマンド、コーディング規約をまとめたものです。

---

## プロジェクト概要

- **プロジェクト名**: Prompt Library（プロンプトライブラリ）
- **目的**: AIツール用プロンプトの管理・使い分け辞書
- **フレームワーク**: Ruby on Rails 7.2.3
- **Ruby バージョン**: 3.3.6
- **データベース**: SQLite3

---

## よく使うコマンド

### サーバー起動・停止

```bash
# サーバー起動
bin/rails server
# または
bin/rails s

# サーバー停止
Ctrl + C
```

### データベース関連

```bash
# マイグレーション実行
bin/rails db:migrate

# データベースリセット（全データ削除）
bin/rails db:reset

# シードデータの投入
bin/rails db:seed

# データベースのセットアップ（作成 + マイグレーション + シード）
bin/rails db:setup

# マイグレーションのロールバック
bin/rails db:rollback

# マイグレーションステータス確認
bin/rails db:migrate:status
```

### コンソール

```bash
# Railsコンソール起動
bin/rails console
# または
bin/rails c

# コンソール内でよく使うコマンド
# - 全プロンプトを取得
Prompt.all

# - 特定のプロンプトを検索
Prompt.find(1)
Prompt.where(ai_tool: 'ChatGPT')

# - 新規作成
Prompt.create(title: 'テスト', content: 'テスト内容', ai_tool: 'Claude')

# - データ削除
Prompt.destroy_all
```

### ジェネレーター

```bash
# モデル作成
bin/rails generate model ModelName field:type

# コントローラー作成
bin/rails generate controller ControllerName action1 action2

# マイグレーション作成
bin/rails generate migration AddColumnToTable column:type

# スキャフォールド作成（モデル + コントローラー + ビュー）
bin/rails generate scaffold ModelName field:type
```

### ルーティング確認

```bash
# 全ルートを確認
bin/rails routes

# 特定のコントローラーのルートのみ表示
bin/rails routes -c prompts

# grep でフィルタリング
bin/rails routes | grep prompts
```

### テスト

```bash
# 全テスト実行
bin/rails test

# 特定のテストファイルのみ実行
bin/rails test test/models/prompt_test.rb

# システムテスト実行
bin/rails test:system
```

### アセット関連

```bash
# アセットのプリコンパイル（本番環境用）
bin/rails assets:precompile

# アセットのクリーンアップ
bin/rails assets:clobber
```

### その他

```bash
# Bundler でgemインストール
bundle install

# gemの更新
bundle update

# 環境情報の確認
bin/rails about

# タスク一覧表示
bin/rails -T
```

---

## ディレクトリ構成

```
prompt_library/
├── app/
│   ├── assets/              # アセット（CSS、画像など）
│   │   └── stylesheets/
│   │       └── application.css
│   ├── controllers/         # コントローラー
│   │   ├── application_controller.rb
│   │   └── prompts_controller.rb
│   ├── helpers/            # ヘルパー
│   ├── javascript/         # JavaScript
│   ├── models/             # モデル
│   │   ├── application_record.rb
│   │   └── prompt.rb
│   └── views/              # ビュー
│       ├── layouts/
│       │   └── application.html.erb
│       └── prompts/
│           ├── index.html.erb
│           ├── show.html.erb
│           ├── new.html.erb
│           ├── edit.html.erb
│           ├── _form.html.erb
│           └── _prompt.html.erb
├── bin/                    # 実行可能スクリプト
├── config/                 # 設定ファイル
│   ├── routes.rb          # ルーティング
│   ├── database.yml       # データベース設定
│   └── environments/      # 環境別設定
├── db/                     # データベース関連
│   ├── migrate/           # マイグレーションファイル
│   ├── seeds.rb           # シードデータ
│   └── schema.rb          # スキーマ定義
├── docs/                   # ドキュメント
│   └── design.md          # 設計書
├── lib/                    # ライブラリ
├── log/                    # ログファイル
├── public/                 # 静的ファイル
├── test/                   # テストファイル
├── tmp/                    # 一時ファイル
├── vendor/                 # サードパーティライブラリ
├── CLAUDE.md              # 開発ガイド（本ファイル）
├── Gemfile                # gem依存関係
├── Gemfile.lock           # gem バージョンロック
└── README.md              # プロジェクトREADME
```

---

## コーディング規約

### Ruby/Rails スタイル

#### インデント・スペース
- インデント: 2スペース
- 行末のスペースは削除
- ファイル末尾には空行を1行入れる

#### 命名規則

```ruby
# クラス名: CamelCase
class PromptLibrary
end

# メソッド名・変数名: snake_case
def create_new_prompt
  user_name = "Alice"
end

# 定数: UPPER_SNAKE_CASE
AI_TOOLS = ['ChatGPT', 'Claude']

# ファイル名: snake_case
# prompts_controller.rb
# prompt.rb
```

#### モデル

```ruby
# バリデーションは上部に記載
class Prompt < ApplicationRecord
  validates :title, presence: true
  validates :content, presence: true
  validates :ai_tool, presence: true

  # 定数
  AI_TOOLS = ['ChatGPT', 'Claude', 'Gemini', 'NotebookLM', 'Copilot', 'その他'].freeze

  # スコープ
  scope :by_ai_tool, ->(tool) { where(ai_tool: tool) }

  # インスタンスメソッド
  def display_title
    title.truncate(50)
  end

  # クラスメソッド
  def self.recent
    order(created_at: :desc)
  end
end
```

#### コントローラー

```ruby
# before_action は上部に記載
class PromptsController < ApplicationController
  before_action :set_prompt, only: %i[show edit update destroy]

  def index
    @prompts = Prompt.all
  end

  # private メソッドは下部に配置
  private

  def set_prompt
    @prompt = Prompt.find(params[:id])
  end

  # Strong Parameters
  def prompt_params
    params.require(:prompt).permit(:title, :content, :ai_tool, :category, :description)
  end
end
```

#### ビュー

```erb
<!-- ERB: 出力あり -->
<%= @prompt.title %>

<!-- ERB: 出力なし（制御構文） -->
<% if @prompt.category.present? %>
  <p><%= @prompt.category %></p>
<% end %>

<!-- リンク -->
<%= link_to "詳細", prompt_path(@prompt), class: "btn" %>

<!-- フォーム -->
<%= form_with(model: @prompt) do |form| %>
  <%= form.label :title %>
  <%= form.text_field :title %>
<% end %>
```

### CSS スタイル

```css
/* セレクタはケバブケース */
.prompt-card {
  background: white;
  border-radius: 8px;
}

/* クラス名は役割を明確に */
.btn-primary {
  background-color: #3498db;
}

/* 複数セレクタは1行ずつ */
h1,
h2,
h3 {
  color: #2c3e50;
}
```

---

## Git コミットメッセージ規約

### フォーマット

```
[タイプ] 変更内容の簡潔な説明

詳細な説明（必要に応じて）
```

### タイプ一覧

- `[add]`: 新機能追加
- `[update]`: 既存機能の修正・改善
- `[fix]`: バグ修正
- `[refactor]`: リファクタリング
- `[style]`: スタイル変更（CSS、フォーマットなど）
- `[docs]`: ドキュメント変更
- `[test]`: テスト追加・修正
- `[chore]`: その他の変更（ビルド、設定など）

### 例

```bash
git commit -m "[add] プロンプト検索機能を追加"
git commit -m "[fix] プロンプト削除時のエラーを修正"
git commit -m "[update] プロンプト一覧のUIを改善"
git commit -m "[docs] README に起動手順を追加"
```

---

## 開発フロー

### 1. 新機能追加の流れ

```bash
# 1. 最新のmainブランチを取得
git checkout main
git pull origin main

# 2. 機能ブランチを作成
git checkout -b feature/機能名

# 3. 開発・テスト
# コード変更
bin/rails test

# 4. コミット
git add .
git commit -m "[add] 機能の説明"

# 5. プッシュ
git push origin feature/機能名

# 6. プルリクエスト作成（GitHubなど）
```

### 2. データベース変更の流れ

```bash
# 1. マイグレーションファイル作成
bin/rails generate migration AddColumnToPrompts column_name:type

# 2. マイグレーションファイル編集
# db/migrate/XXXXXX_add_column_to_prompts.rb

# 3. マイグレーション実行
bin/rails db:migrate

# 4. 動作確認
bin/rails console

# 5. テストデータ更新（必要に応じて）
# db/seeds.rb を編集
bin/rails db:seed
```

---

## トラブルシューティング

### サーバーが起動しない

```bash
# Pumaのプロセスが残っている場合
pkill -9 puma

# tmp/pids/server.pid を削除
rm tmp/pids/server.pid

# 再起動
bin/rails server
```

### データベースエラー

```bash
# データベースをリセット
bin/rails db:reset

# スキーマを再読み込み
bin/rails db:schema:load
```

### アセットが反映されない

```bash
# キャッシュクリア
bin/rails tmp:clear

# サーバー再起動
```

### gem のインストールエラー

```bash
# Bundler を更新
gem update bundler

# gemを再インストール
bundle install

# bundle のキャッシュをクリア
bundle clean --force
```

---

## ベストプラクティス

### セキュリティ

1. **Strong Parameters を必ず使用**
   ```ruby
   def prompt_params
     params.require(:prompt).permit(:title, :content, :ai_tool, :category, :description)
   end
   ```

2. **機密情報は環境変数に**
   - `config/credentials.yml.enc` を使用
   - `.env` ファイル（git 管理外）

3. **SQLインジェクション対策**
   ```ruby
   # 良い例: プレースホルダーを使用
   Prompt.where("title LIKE ?", "%#{keyword}%")

   # 悪い例: 文字列連結
   Prompt.where("title LIKE '%#{keyword}%'")
   ```

### パフォーマンス

1. **N+1クエリを避ける**
   ```ruby
   # includes でプリロード
   @prompts = Prompt.includes(:category).all
   ```

2. **必要なデータのみ取得**
   ```ruby
   # select で必要なカラムのみ
   Prompt.select(:id, :title, :ai_tool)
   ```

3. **ページネーション導入**
   ```ruby
   # kaminai gem を使用
   @prompts = Prompt.page(params[:page]).per(20)
   ```

### コードの可読性

1. **メソッドは短く**
   - 1メソッドは10行以内が理想

2. **意味のある変数名**
   ```ruby
   # 良い例
   user_prompts = current_user.prompts

   # 悪い例
   data = current_user.prompts
   ```

3. **コメントは「なぜ」を説明**
   ```ruby
   # 良い例: 理由を説明
   # ゲストユーザーはプロンプトを10件までしか作成できない
   if current_user.guest? && current_user.prompts.count >= 10
     return false
   end

   # 悪い例: コードを説明
   # プロンプトの数が10以上の場合falseを返す
   if current_user.prompts.count >= 10
     return false
   end
   ```

---

## 参考リンク

- [Ruby on Rails ガイド](https://railsguides.jp/)
- [Ruby Style Guide](https://github.com/rubocop/ruby-style-guide)
- [Rails Style Guide](https://github.com/rubocop/rails-style-guide)
- [Better Specs](https://www.betterspecs.org/)

---

## 更新履歴

- 2026-01-07: 初版作成
