#!/usr/bin/env ruby
# encoding: utf-8
require "csv"
require_relative "common"

cgi, session, sid = start_app
page_start("読込")

message = ""

if cgi.request_method == "POST"
  upload = (cgi.params["csv_file"] || []).first

  if upload.nil? || !upload.respond_to?(:read)
    message = "CSVファイルを選択してください"
  else
    begin
      data = upload.read
      data = data.force_encoding("UTF-8")
      data = data.sub(/\A\uFEFF/, "")

      rows = CSV.parse(data, headers: true)

      required_headers = ["タイトル", "作者", "出版社"]

      unless rows.headers == required_headers
        raise "CSVファイルの見出しが正しくありません"
      end

      added = 0
      skipped = 0
      invalid = 0

      DB.transaction do
        rows.each do |row|
          title = row["タイトル"].to_s.strip
          author = row["作者"].to_s.strip
          publisher = row["出版社"].to_s.strip

          if title.empty? && author.empty? && publisher.empty?
            next
          end

          if title.empty? || author.empty? || publisher.empty?
            invalid += 1
            next
          end

          DB.execute(
            "INSERT OR IGNORE INTO books
             (session_id, title, author, publisher)
             VALUES (?, ?, ?, ?)",
            [sid, title, author, publisher]
          )

          if DB.changes > 0
            added += 1
          else
            skipped += 1
          end
        end
      end

      message = "#{added}冊を新しく登録しました"
      message += " #{skipped}冊は重複していたためスキップしました" if skipped > 0
      message += " #{invalid}行は入力不足で登録できませんでした" if invalid > 0

    rescue CSV::MalformedCSVError
      message = "ファイルの形式が正しくありません"
    rescue => e
      message = "読み込みに失敗しました#{h(e.message)}"
    end
  end
end

puts <<~HTML
  <section class="panel">
    <h3>CSVファイルを読み込む</h3>

HTML

unless message.empty?
  puts "<p class='message'>#{h(message)}</p>"
end

puts <<~HTML
    <form method="post" action="import.rb" enctype="multipart/form-data">
      <div class="form-group">
        <label for="csv_file">CSVファイル</label>
        <input type="file" id="csv_file" name="csv_file"
          accept=".csv,text/csv" required>
      </div>

      <input type="submit" value="CSVファイルを読み込む">
    </form>
  </section>
HTML

page_end
session.close