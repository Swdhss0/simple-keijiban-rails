# =============================================================
# Dockerfile
# 「Railsが動く部屋（コンテナ）」を作るための設計図です。
# docker compose build を実行すると、この上から順番に実行されます。
# =============================================================

# --- 1. ベースになるイメージ（土台）を選ぶ ---
# Rubyがすでにインストールされた公式イメージを使います。
# 自分でRubyをインストールする手間が省けるので、一番簡単な方法です。
# Rails 8 は Ruby 3.2 以上が必要なので 3.4 を指定しています。
# （"latest" ではなくバージョンを固定する理由：
#   ある日突然Rubyのバージョンが変わって動かなくなる事故を防ぐため）
FROM ruby:3.4

# --- 2. OSレベルで必要なソフトをインストールする ---
# build-essential : gemの一部はインストール時にC言語のコンパイルが必要なため
# libpq-dev       : PostgreSQLに接続するgem「pg」のビルドに必要なため
# postgresql-client : psqlコマンド等を使えるようにするため（DBの中身確認に便利）
#
# apt-get update    : パッケージ一覧を最新にする（これを忘れるとinstallに失敗しがち）
# --no-install-recommends : 余計なおまけを入れず、イメージを軽くする
# rm -rf /var/lib/apt/lists/* : 不要になった一覧ファイルを消してイメージを小さくする
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
      build-essential \
      libpq-dev \
      postgresql-client && \
    rm -rf /var/lib/apt/lists/*

# --- 3. 作業ディレクトリを決める ---
# 以降のコマンドはすべてコンテナ内の /app で実行されます。
# docker-compose.yml で、あなたのPCのフォルダをここに共有します。
WORKDIR /app

# --- 4. Railsをインストールする ---
# まだRailsプロジェクトが存在しない（Gemfileがない）ため、
# 「rails new」コマンドを使えるように、Rails本体だけ先にインストールします。
# 特定のバージョンにしたい場合は例えば次のように書きます：
#   RUN gem install rails -v 8.0.2
RUN gem install rails

# --- 5. コンテナ起動時のデフォルト動作 ---
# docker-compose.yml 側で command を指定するので、ここでは bash を起動するだけにします。
CMD ["bash"]
