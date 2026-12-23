#!/usr/bin/env ruby
# encoding: utf-8
require_relative "common"

cgi, session, sid = start_app
page_start("追加")

message = ""
titles_text = ""
author = ""
publisher = ""

if cgi.request_method == "POST"
  titles_text = (cgi.params["titles"] || [""]).first.to_s
  author = (cgi.params["author"] || [""]).first.to_s.strip
  publisher = (cgi.params["publisher"] || [""]).first.to_s.strip

  titles = titles_text.lines.map(&:strip).reject(&:empty?)

  if titles.empty? || author.empty? || publisher.empty?
    message = "タイトル・作者・出版社をすべて入力してください"
  else
    added = 0
    skipped = 0

    DB.transaction do
      titles.each do |title|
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

    message = "#{added}冊を登録しました"
    message += " #{skipped}冊は重複していたため登録しませんでした" if skipped > 0

    titles_text = ""
    author = ""
    publisher = ""
  end
end


unless message.empty?
  puts "<p class='message'>#{h(message)}</p>"
end

puts <<~HTML
    <form method="post" action="add.rb">

      <div class="form-group">
        <label for="titles">タイトル</label>
        <p class="form-help">
          ※一行に一冊ずつ入力することで、複数冊登録できます
        </p>
        <textarea id="titles" name="titles" rows="7">#{h(titles_text)}</textarea>
      </div>

      <div class="form-group">
        <label for="author">作者</label>
        <input type="text" id="author" name="author"

          value="#{h(author)}">
      </div>

      <div class="form-group">
        <label for="publisher">出版社</label>
        <input type="text" id="publisher" name="publisher"
          value="#{h(publisher)}">
      </div>

      <input type="submit" value="登録する">
    </form>
  </section>
HTML

page_end
session.close
