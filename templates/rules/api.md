---
paths:
  - "src/api/**"
  - "src/routes/**"
  - "app/api/**"
  - "pages/api/**"
  - "server/routes/**"
---

# APIルール

- 入力は必ずバリデーションする（Zod、joi等のスキーマライブラリ推奨）
- エラーレスポンスは構造化する（status, message, code フィールド）
- 認証チェックをミドルウェアで一元化する
- SQLインジェクション対策: パラメタライズドクエリを使用
- XSS対策: ユーザー入力をエスケープ
- レート制限を考慮する
