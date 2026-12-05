
## 使い方

好きなフォルダ（例: `rails-learning`）に2つのファイルを置いて、そのフォルダで次を順番に実行します。

**1. イメージをビルド**
```
docker compose build
```

**2. Railsプロジェクトを作成**（ここは自分で入力する部分です）
```
docker compose run --rm web rails new . --database=postgresql --skip-docker
```
- `.` は「今のフォルダに作る」という意味です。
- `--database=postgresql` でPostgreSQL用の設定とgemが入ります。
- `--skip-docker` を付けないと、Rails自身が作る `Dockerfile` が今回のファイルと衝突します。

**3. `config/database.yml` を編集**

`default:` の部分を次のようにします。`docker-compose.yml` で渡した環境変数を読み取る形です。

```yaml
default: &default
  adapter: postgresql
  encoding: unicode
  max_connections: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
  host: <%= ENV.fetch("DB_HOST", "db") %>
  username: <%= ENV.fetch("DB_USER", "postgres") %>
  password: <%= ENV.fetch("DB_PASSWORD", "password") %>
```
`max_connections` の行はRailsのバージョンによって `pool:` になっていることがあります。その行はそのまま残してください。

**4. DBを作成して起動**
```
docker compose run --rm web bin/rails db:create
docker compose up
```
ブラウザで http://localhost:3000 を開いて、Railsの画面が出れば成功です。

## よく使うコマンド

- 停止: `Ctrl + C`、またはバックグラウンド起動なら `docker compose down`
- Railsコマンド: `docker compose run --rm web bin/rails generate model ...` のように実行します。
- gem追加後: `docker compose run --rm web bundle install`
- DBの中身確認: `docker compose exec db psql -U postgres`

## ポイント

- コードはPC側のフォルダに残るので、普段のエディタで編集できます。
- DBのデータはボリュームに保存されます。`docker compose down` では消えず、`down -v` を付けたときだけ消えます。
- Rails 8の標準構成はNode.jsなしで動くので、Node.jsは入れていません。

Rails 7系など特定のバージョンで学びたい場合は、`Dockerfile` の `gem install rails` にバージョンを付ける方法がコメントに書いてあります。
