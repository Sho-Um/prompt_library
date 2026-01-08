# プロンプトライブラリ 設計書

## 概要

AIツールにおけるプロンプト管理台帳 兼 使い分け辞書

ChatGPT、Claude、Gemini、NotebookLMなど、複数のAIツールで使用するプロンプトを一元管理し、用途に応じて使い分けるためのWebアプリケーション。

---

## 機能仕様

### 1. プロンプト一覧表示（index）

**URL**: `/` または `/prompts`

**機能**:
- 登録されている全プロンプトをカード形式で一覧表示
- 各カードには以下の情報を表示：
  - プロンプトタイトル
  - AIツール（バッジ表示）
  - カテゴリ（設定されている場合）
  - プロンプト内容（150文字まで省略表示）
  - 説明（100文字まで省略表示、設定されている場合）
- 各プロンプトに対するアクション：
  - 詳細ボタン
  - 編集ボタン
  - 削除ボタン
- 新規プロンプト作成ボタン
- プロンプトが0件の場合、空メッセージを表示

### 2. プロンプト詳細表示（show）

**URL**: `/prompts/:id`

**機能**:
- 選択したプロンプトの詳細情報を表示
- 表示項目：
  - タイトル
  - AIツール（バッジ表示）
  - カテゴリ（設定されている場合）
  - プロンプト内容（全文、整形表示）
  - 説明（設定されている場合）
- アクション：
  - 編集ボタン
  - 一覧に戻るボタン
  - 削除ボタン（確認ダイアログ付き）

### 3. プロンプト新規作成（new/create）

**URL**: `/prompts/new`

**機能**:
- 新しいプロンプトを登録
- 入力フォーム：
  - タイトル（必須、テキストフィールド）
  - プロンプト内容（必須、テキストエリア、10行表示）
  - AIツール（必須、セレクトボックス）
  - カテゴリ（任意、テキストフィールド）
  - 説明（任意、テキストエリア）
- バリデーション：
  - タイトル、プロンプト内容、AIツールは必須
  - エラーがある場合、エラーメッセージを表示
- 保存成功時、詳細ページにリダイレクト

### 4. プロンプト編集（edit/update）

**URL**: `/prompts/:id/edit`

**機能**:
- 既存プロンプトの編集
- 入力フォームは新規作成と同様
- 既存データが初期値として入力済み
- 更新成功時、詳細ページにリダイレクト

### 5. プロンプト削除（destroy）

**機能**:
- プロンプトの削除
- 削除確認ダイアログ表示
- 削除成功時、一覧ページにリダイレクト

---

## 構造仕様

### ER図

```
┌─────────────────────┐
│      prompts        │
├─────────────────────┤
│ id (PK)             │
│ title               │
│ content             │
│ ai_tool             │
│ category            │
│ description         │
│ created_at          │
│ updated_at          │
└─────────────────────┘
```

### テーブル定義

#### prompts テーブル

| カラム名 | データ型 | NULL | デフォルト | 説明 |
|---------|---------|------|-----------|------|
| id | integer | NO | - | 主キー（自動採番） |
| title | string | NO | - | プロンプトのタイトル |
| content | text | NO | - | プロンプトの本文 |
| ai_tool | string | NO | - | 使用するAIツール |
| category | string | YES | NULL | カテゴリ（任意） |
| description | text | YES | NULL | プロンプトの説明（任意） |
| created_at | datetime | NO | - | 作成日時 |
| updated_at | datetime | NO | - | 更新日時 |

**インデックス**:
- PRIMARY KEY: id

**バリデーション**:
- title: 必須
- content: 必須
- ai_tool: 必須

---

## モデル定義

### Prompt モデル

**ファイル**: `app/models/prompt.rb`

**バリデーション**:
- `title`: presence（必須）
- `content`: presence（必須）
- `ai_tool`: presence（必須）

**定数**:
- `AI_TOOLS`: 選択可能なAIツールのリスト
  ```ruby
  ['ChatGPT', 'Claude', 'Gemini', 'NotebookLM', 'Copilot', 'その他']
  ```

---

## ルーティング

```ruby
# config/routes.rb
Rails.application.routes.draw do
  resources :prompts
  root "prompts#index"
end
```

**生成されるルート**:

| HTTPメソッド | パス | コントローラ#アクション | 用途 |
|-------------|------|---------------------|------|
| GET | / | prompts#index | ルートパス |
| GET | /prompts | prompts#index | 一覧表示 |
| GET | /prompts/new | prompts#new | 新規作成フォーム |
| POST | /prompts | prompts#create | 新規作成処理 |
| GET | /prompts/:id | prompts#show | 詳細表示 |
| GET | /prompts/:id/edit | prompts#edit | 編集フォーム |
| PATCH/PUT | /prompts/:id | prompts#update | 更新処理 |
| DELETE | /prompts/:id | prompts#destroy | 削除処理 |

---

## コントローラ

### PromptsController

**ファイル**: `app/controllers/prompts_controller.rb`

**アクション**:

1. **index**: 全プロンプトを取得して一覧表示
2. **show**: 特定のプロンプトを表示
3. **new**: 新規プロンプト作成フォームを表示
4. **edit**: 既存プロンプト編集フォームを表示
5. **create**: 新規プロンプトを保存
6. **update**: 既存プロンプトを更新
7. **destroy**: プロンプトを削除

**Strong Parameters**:
```ruby
params.require(:prompt).permit(:title, :content, :ai_tool, :category, :description)
```

---

## ビュー

### ビューファイル一覧

```
app/views/prompts/
├── index.html.erb      # 一覧ページ
├── show.html.erb       # 詳細ページ
├── new.html.erb        # 新規作成ページ
├── edit.html.erb       # 編集ページ
├── _form.html.erb      # フォーム部分テンプレート
├── _prompt.html.erb    # プロンプトカード部分テンプレート
├── index.json.jbuilder # JSON API用（一覧）
├── show.json.jbuilder  # JSON API用（詳細）
└── _prompt.json.jbuilder # JSON API用（部分テンプレート）
```

### スタイリング

**ファイル**: `app/assets/stylesheets/application.css`

**主なスタイルクラス**:
- `.header`: ページヘッダー
- `.prompt-card`: プロンプトカード
- `.badge`: AIツールバッジ
- `.btn`, `.btn-primary`, `.btn-secondary`, `.btn-danger`: ボタン
- `.prompt-actions`: アクションボタン領域
- `.empty-message`: 空メッセージ
- `.show-container`: 詳細ページコンテナ
- `.prompt-meta`: メタ情報表示
- `.prompt-content`: プロンプト内容表示
- `.prompt-description`: 説明表示
- `.actions`: アクションボタン領域（詳細ページ）

---

## データベース

**使用DB**: SQLite3（開発環境）

**マイグレーションファイル**: `db/migrate/20260107012844_create_prompts.rb`

---

## サンプルデータ

**ファイル**: `db/seeds.rb`

以下の4件のサンプルプロンプトが登録されます：

1. **コード説明用プロンプト** (ChatGPT / プログラミング)
2. **長文要約プロンプト** (Claude / 文章作成)
3. **ブレインストーミング用** (Gemini / アイデア出し)
4. **ソース分析プロンプト** (NotebookLM / リサーチ)

---

## 技術スタック

- **フレームワーク**: Ruby on Rails 7.2.3
- **Ruby**: 3.3.6
- **データベース**: SQLite3
- **フロントエンド**:
  - Turbo
  - Stimulus
  - Importmap
- **スタイリング**: Pure CSS（カスタムスタイル）
- **サーバー**: Puma

---

## 検索機能仕様

### 概要

複数フィールドを対象とした横断的なキーワード検索機能。ユーザーはタイトル、プロンプト内容、説明から同時にキーワードを検索できます。

### 検索フロー

```
ユーザー入力
    ↓
検索フォーム (indexページ)
    ↓
GET /prompts?q=keyword
    ↓
PromptsController#index
    ↓
Prompt.search_by_keyword(keyword)
    ↓
検索結果を一覧表示
```

### 検索対象フィールド

| フィールド | データ型 | 説明 |
|-----------|---------|------|
| title | string | プロンプトのタイトル |
| content | text | プロンプト本文 |
| description | text | プロンプトの説明 |

### UI仕様

#### 検索フォーム配置
- **位置**: プロンプト一覧ページ（/prompts）のヘッダー下部
- **外観**: 白背景、丸角、シャドウ効果
- **構成**: テキストフィールド + 検索ボタン

#### フォーム要素
- **テキストフィールド**:
  - placeholder: "キーワードを入力..."
  - 前回の検索キーワードを保持表示

- **検索ボタン**:
  - class: "btn btn-primary"
  - テキスト: "検索"

#### 検索情報表示
- 検索実行時、キーワードと検索結果件数を表示
- 例: "' Ruby ' の検索結果: 5 件"
- "すべて表示"リンクでクエリをクリア

### 実装仕様

#### モデルレイヤー
```ruby
# Prompt モデルのスコープ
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
```

#### コントローラーレイヤー
```ruby
def index
  keyword = params[:q]
  @prompts = Prompt.search_by_keyword(keyword)
  @search_keyword = keyword
end
```

#### パラメーター
- `q`: 検索キーワード（クエリパラメータ）

### セキュリティ考慮事項

1. **SQLインジェクション対策**
   - プレースホルダー（?）を使用
   - 文字列リテラル結合は使用禁止

2. **ユーザー入力検証**
   - 空文字列時は全件検索
   - キーワード長制限（将来実装）: 推奨 500文字以下

### パフォーマンス考慮事項

1. **インデックス推奨**
   - `prompts.title`: 検索性能向上
   - `prompts.ai_tool`: フィルタリング機能対応

2. **ページネーション**
   - データ件数が100件を超える場合の導入を検討
   - kaminai gem の利用推奨

### CSS スタイルクラス一覧

| クラス名 | 説明 |
|---------|------|
| .search-container | 検索フォーム全体コンテナ |
| .search-form | フォーム要素 |
| .search-input | テキスト入力フィールド |
| .search-btn | 検索ボタン |
| .search-info | 検索情報表示エリア |
| .result-count | 結果件数 |
| .clear-search | "すべて表示"リンク |

### ルーティング

既存ルーティング（resources :prompts）で対応:
- GET /prompts?q=keyword → PromptsController#index

---

## フィルタリング機能仕様

### 概要

AIツールやカテゴリでプロンプトを絞り込む機能。検索機能と組み合わせて使用可能。

### フィルタリング対象フィールド

| フィールド | データ型 | 説明 |
|-----------|---------|------|
| ai_tool | string | AIツール（ChatGPT, Claude, Gemini等） |
| category | string | カテゴリ（ユーザー定義） |

### UI仕様

#### フィルターフォーム配置
- **位置**: 検索フォームの下部（同じフォーム内）
- **外観**: ボーダーで検索エリアと分離
- **構成**: AIツール選択 + カテゴリ選択 + フィルター適用ボタン + クリアリンク

#### フィルター選択
- **AIツール**: セレクトボックス（「すべて」+ 6種類のAIツール）
- **カテゴリ**: セレクトボックス（「すべて」+ DBから動的取得）

#### フィルター情報表示
- フィルター適用中は条件と件数を表示
- 例: "'Ruby' の検索結果 | AIツール: Claude | カテゴリ: プログラミング : 3 件"

### 実装仕様

#### モデルレイヤー

```ruby
# AIツールでフィルタリング
scope :filter_by_ai_tool, ->(ai_tool) {
  ai_tool.present? ? where(ai_tool: ai_tool) : all
}

# カテゴリでフィルタリング
scope :filter_by_category, ->(category) {
  category.present? ? where(category: category) : all
}

# 既存カテゴリ一覧を取得
def self.available_categories
  distinct.pluck(:category).compact.sort
end
```

#### コントローラーレイヤー

```ruby
def index
  keyword = params[:q]
  ai_tool_filter = params[:ai_tool]
  category_filter = params[:category]

  @prompts = Prompt.all
                   .search_by_keyword(keyword)
                   .filter_by_ai_tool(ai_tool_filter)
                   .filter_by_category(category_filter)

  @search_keyword = keyword
  @ai_tool_filter = ai_tool_filter
  @category_filter = category_filter
  @available_categories = Prompt.available_categories
end
```

#### パラメーター
- `ai_tool`: AIツールフィルター（クエリパラメータ）
- `category`: カテゴリフィルター（クエリパラメータ）

### CSS スタイルクラス一覧

| クラス名 | 説明 |
|---------|------|
| .filter-section | フィルターセクション全体 |
| .filter-title | フィルタータイトル |
| .filter-row | フィルター要素の行 |
| .filter-group | 各フィルター項目のグループ |
| .filter-label | フィルターラベル |
| .filter-select | セレクトボックス |
| .filter-actions | ボタンエリア |
| .filter-info | フィルター情報表示エリア |

### ルーティング

既存ルーティングで対応:
- GET /prompts?ai_tool=Claude&category=プログラミング → PromptsController#index

---

## プロンプト複製機能仕様

### 概要

既存のプロンプトをコピーして新しいプロンプトを作成する機能。

### 機能フロー

```
一覧/詳細ページ
    ↓
「複製」ボタンクリック
    ↓
GET /prompts/:id/duplicate
    ↓
PromptsController#duplicate
    ↓
新規作成フォームに元の内容を引き継ぎ表示
    ↓
ユーザーが編集・保存
    ↓
新しいプロンプトが作成
```

### UI仕様

#### 複製ボタン配置
- **一覧ページ**: 各プロンプトカードのアクションエリア
- **詳細ページ**: アクションボタン群

#### 複製時の動作
- 元のプロンプトの全フィールドを引き継ぐ
- タイトルに「(コピー)」を自動付与
- 新規作成フォームが表示される
- ユーザーが編集して保存

### 実装仕様

#### コントローラーレイヤー

```ruby
def duplicate
  original_prompt = Prompt.find(params[:id])
  @prompt = original_prompt.dup
  @prompt.title = "#{original_prompt.title} (コピー)"
  render :new
end
```

### ルーティング

```ruby
resources :prompts do
  member do
    get :duplicate
  end
end
```

生成されるルート:
- GET /prompts/:id/duplicate → prompts#duplicate
- ヘルパー: `duplicate_prompt_path(prompt)`

---

## プロンプトコピー機能仕様

### 概要

プロンプト内容をワンクリックでクリップボードにコピーする機能。

### 機能フロー

```
ユーザー
    ↓
コピーボタンクリック
    ↓
Stimulus Controller (copy_controller.js)
    ↓
Clipboard API でコピー実行
    ↓
視覚的フィードバック表示
    ↓
2秒後に元の状態に戻る
```

### UI仕様

#### コピーボタン配置
- **一覧ページ**: 各プロンプトカードのアクションボタンエリア
- **詳細ページ**: プロンプト内容エリアの右上

#### ボタンデザイン
- **通常時**: アクセントカラー背景（`bg-dark-accent`）
- **コピー成功時**: 緑背景（`bg-green-600`）+ テキスト「コピーしました！」
- **コピー失敗時**: 赤背景（`bg-red-600`）+ テキスト「コピー失敗」
- **フィードバック時間**: 2秒間

#### アイコン
- 詳細ページではクリップボードアイコン付き
- 一覧ページではテキストのみ

### 実装仕様

#### Stimulus Controller

**ファイル**: `app/javascript/controllers/copy_controller.js`

**ターゲット**:
- `source`: コピー元のテキスト要素
- `button`: コピーボタン要素

**アクション**:
- `copy`: クリック時にClipboard APIでテキストをコピー

**処理フロー**:
1. `source` ターゲットからテキスト取得
2. `navigator.clipboard.writeText()` でコピー
3. 成功時: ボタンテキスト変更、背景色を緑に変更
4. 失敗時: ボタンテキスト変更、背景色を赤に変更
5. 2秒後: 元の状態に戻す

#### ビューの実装

一覧ページ:
```erb
<div data-controller="copy">
  <span data-copy-target="source" class="hidden"><%= prompt.content %></span>
  <button data-copy-target="button" data-action="click->copy#copy" class="...">
    コピー
  </button>
</div>
```

詳細ページ:
```erb
<div data-controller="copy">
  <button data-copy-target="button" data-action="click->copy#copy" class="...">
    <svg>...</svg> コピー
  </button>
  <pre data-copy-target="source" class="..."><%= @prompt.content %></pre>
</div>
```

### セキュリティ考慮事項

1. **Clipboard API の制限**:
   - HTTPS環境のみで動作
   - ユーザーのインタラクション（クリック）が必要

2. **エラーハンドリング**:
   - Clipboard APIが利用できない場合のエラー表示
   - コンソールにエラーログ出力

### ブラウザ互換性

- **対応**: Chrome 63+, Firefox 53+, Safari 13.1+, Edge 79+
- **非対応時**: エラーメッセージ表示

---

## お気に入り機能仕様

### 概要

プロンプトに星マークを付けて管理し、お気に入りのプロンプトを素早く見つけられる機能。

### 機能フロー

```
ユーザー
    ↓
星アイコンクリック
    ↓
PATCH /prompts/:id/toggle_favorite
    ↓
PromptsController#toggle_favorite
    ↓
Prompt#toggle_favorite!
    ↓
Turbo Stream でUI更新
    ↓
星アイコンの状態が切り替わる
```

### データベース変更

#### prompts テーブルへのカラム追加

| カラム名 | データ型 | NULL | デフォルト | インデックス | 説明 |
|---------|---------|------|-----------|------------|------|
| favorite | boolean | NO | false | あり | お気に入りフラグ |

**マイグレーション**:
```ruby
add_column :prompts, :favorite, :boolean, default: false, null: false
add_index :prompts, :favorite
```

### UI仕様

#### 星アイコン配置
- **一覧ページ**: タイトルの左側
- **詳細ページ**: タイトルの左側

#### アイコンの状態
- **お気に入り（true）**: 塗りつぶされた黄色の星（Heroicons Solid）
- **非お気に入り（false）**: 輪郭のみのグレーの星（Heroicons Outline）
- **ホバー時**: 輪郭の星が黄色に変化

#### お気に入りフィルター
- フィルターバーに「お気に入り」セレクトボックスを追加
- オプション: 「すべて」「お気に入りのみ」
- 選択時、お気に入りのプロンプトのみ表示

#### ソート
- お気に入りのプロンプトが一覧の上位に表示される
- お気に入り内では更新日時の降順

### 実装仕様

#### モデルレイヤー

**ファイル**: `app/models/prompt.rb`

**スコープ**:
```ruby
# お気に入りフィルター
scope :filter_by_favorite, ->(favorite_only) {
  if favorite_only == "true" || favorite_only == true
    where(favorite: true)
  else
    all
  end
}

# お気に入り順ソート
scope :order_by_favorite, -> {
  order(favorite: :desc, updated_at: :desc)
}
```

**インスタンスメソッド**:
```ruby
def toggle_favorite!
  update(favorite: !favorite)
end
```

#### コントローラーレイヤー

**ファイル**: `app/controllers/prompts_controller.rb`

**新規アクション**:
```ruby
def toggle_favorite
  @prompt.toggle_favorite!

  respond_to do |format|
    format.html { redirect_to request.referer || prompts_path }
    format.turbo_stream
  end
end
```

**indexアクションの変更**:
- `params[:favorite]` を受け取る
- `.filter_by_favorite(favorite_filter)` を追加
- `.order_by_favorite` を追加

#### ルーティング

```ruby
resources :prompts do
  member do
    get :duplicate
    patch :toggle_favorite  # 新規追加
  end
end
```

**生成されるルート**:
- PATCH /prompts/:id/toggle_favorite → prompts#toggle_favorite
- ヘルパー: `toggle_favorite_prompt_path(@prompt)`

#### ビューレイヤー

**部分テンプレート**: `app/views/prompts/_favorite_button.html.erb`

星アイコンのSVGとbutton_toを含む部分テンプレート。
- `button_to` でPATCHリクエスト
- Turbo Frameを使用してページリロードなしで更新
- 条件分岐でお気に入り状態により異なるアイコンを表示

**Turbo Stream**: `app/views/prompts/toggle_favorite.turbo_stream.erb`

```erb
<%= turbo_stream.replace "favorite_button_#{@prompt.id}" do %>
  <%= render 'prompts/favorite_button', prompt: @prompt %>
<% end %>
```

### パフォーマンス考慮事項

1. **インデックス**:
   - `favorite` カラムにインデックスを作成
   - フィルタリングとソートの高速化

2. **N+1クエリ対策**:
   - 現状は単一テーブルのみなので問題なし

### フィルターの組み合わせ

お気に入り機能は既存のフィルターと組み合わせ可能：
- お気に入り + キーワード検索
- お気に入り + AIツール
- お気に入り + カテゴリ
- すべての組み合わせ

### 既存データへの影響

- `default: false` により既存プロンプトは非お気に入りとして扱われる
- マイグレーション実行時にデータ損失なし

---

## 今後の拡張候補

### フェーズ2（検索・フィルタ機能）✅ 実装済み
- ✅ キーワード検索機能
- ✅ AIツールでのフィルタリング
- ✅ カテゴリでのフィルタリング
- ✅ プロンプト複製機能

### フェーズ3（ユーザビリティ向上）✅ 実装済み
- ✅ プロンプト内容のコピーボタン（JavaScript）
- ✅ お気に入り機能
- 使用頻度のトラッキング

### フェーズ4（高度な機能）
- タグ機能（多対多関係）
- プロンプトのバージョン管理
- ユーザー認証・マルチユーザー対応
- プロンプトの共有機能

### フェーズ5（AI連携）
- 各AIツールのAPI連携
- アプリ内でプロンプトを実行
- 実行結果の保存
