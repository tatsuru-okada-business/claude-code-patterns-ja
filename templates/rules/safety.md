# 変更の安全性ルール

- ファイル編集・テスト実行・ローカル操作 → 自由に実行してよい
- ファイル削除・git push・PR作成・外部サービス投稿 → 必ず確認してから実行
- --no-verify、force-push、main/masterへの直接push → 禁止
- .env、credentials、シークレットをコミットしない
- ロックファイル（package-lock.json等）を直接編集しない。パッケージマネージャ経由で更新する
