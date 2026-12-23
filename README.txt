「この本持ってたっけ」

■ 構成
- index.rb    本の一覧・検索
- add.rb      本の追加（複数タイトルの一括登録にも対応）
- delete.rb   本の検索・選択削除
- common.rb   CGI・セッション・HTML共通処理
- database.rb SQLiteデータベースの作成・接続
- export.db   本のリストをCSVファイルで出力
- import.db　　本のリストをCSVで読み込み
- db/books.db データベースファイル（初回実行時に作成）


■ セッションについて
CGI::Sessionを使い、セッションIDごとに本のデータを分けています。
アカウント登録・ログイン機能はありません。
セッション切れに関する独自処理は実装していません。
