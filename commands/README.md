# commands/ -- 管理コマンド

プロジェクトの初期化、診断、テストを行う3つのコマンドです。

## コマンド一覧

### /init-harness（初期化）

プロジェクトを分析して CLAUDE.md と `.claude/rules/` を自動生成するコマンドです。言語、フレームワーク、パッケージマネージャ、テストフレームワーク等を自動検出し、プロジェクトに最適な設定を生成します。

- **生成物**: CLAUDE.md、quality.md、safety.md、testing.md、api.md（API検出時）
- **オプション**: `--global` でユーザーレベル（`~/.claude/rules/`）にも適用
- **既存ファイル**: マージし、上書きしません

### /health-check（診断）

プロジェクトの健康状態を5項目で診断するコマンドです。Git状態、CLAUDE.mdの有無、ルール設定、テスト設定、リンター/フォーマッター設定をチェックし、問題があれば対処法を案内します。

- **チェック項目**: Git、CLAUDE.md、.claude/rules/、テスト、フォーマッター
- **モデル呼び出し**: 無効（`disable-model-invocation: true`）

### /run-hooks-test（フック動作テスト）

フックの動作を手動でテストするコマンドです。各フックスクリプトにテスト用の入力を渡し、期待通りの終了コードが返るかを確認します。

- **テスト内容**: lint-guard（ブロック/通過）、agent-guard（ブロック/通過）
- **モデル呼び出し**: 無効（`disable-model-invocation: true`）
