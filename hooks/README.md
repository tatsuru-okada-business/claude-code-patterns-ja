# hooks/ -- 自動実行フック

ファイル編集やエージェント起動時に自動実行される5つのシェルスクリプトです。`hooks.json` で実行タイミングとマッチ条件が定義されています。

## フック一覧

### PreToolUse（ツール実行前）

#### agent-guard.sh

サブエージェント起動前にプロンプトの品質をチェックします。プロンプトが100文字未満の場合、コンテキスト不足の可能性があるとして再考を促します（exit 2）。

- **マッチ条件**: `Agent`
- **タイムアウト**: 3秒

#### lint-guard.sh

ロックファイル（package-lock.json、yarn.lock等）やビルド成果物（*.min.js、dist/、build/等）への直接書き込みをブロックします。

- **マッチ条件**: `Write|Edit`
- **タイムアウト**: 3秒

### PostToolUse（ツール実行後）

#### auto-format.sh

ファイル書き込み後に自動フォーマットを実行します。プロジェクトの設定ファイルを検出し、biome、prettier、ruff のいずれかで整形します。

- **マッチ条件**: `Write|Edit`
- **タイムアウト**: 10秒
- **対応**: biome（JS/TS）、prettier（JS/TS/CSS/MD等）、ruff（Python）

#### typecheck.sh

TypeScript/Pythonファイルの変更後に型チェックを実行します。tsc/pyrightの出力から変更ファイルに関するエラーのみを抽出して報告します。

- **マッチ条件**: `Write|Edit`
- **タイムアウト**: 20秒
- **実行モード**: 非同期（asyncRewake: true）

#### auto-test.sh

変更ファイルに対応するテストファイルを自動検出し、実行します。vitest、jest、pytest、cargo test、go test に対応しています。

- **マッチ条件**: `Write|Edit`
- **タイムアウト**: 60秒
- **実行モード**: 非同期（asyncRewake: true）

## 終了コード規約

| コード | 意味 |
|--------|------|
| `exit 0` | 通過（許可） |
| `exit 2` | ブロック（Claudeに再考を促す） |

## 設定ファイル

`hooks.json` でフックの実行タイミング、マッチ条件、タイムアウト、非同期実行を設定しています。
