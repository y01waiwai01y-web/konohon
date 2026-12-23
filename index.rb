#!/usr/bin/env ruby
# encoding: utf-8
require_relative "common"

cgi, session, sid = start_app
page_start("一覧")

keyword = (cgi.params["keyword"] || [""]).first.to_s.strip
column = (cgi.params["column"] || ["title"]).first.to_s

allowed_columns = ["title", "author", "publisher"]
column = "title" unless allowed_columns.include?(column)

if keyword.empty?
  books = DB.execute(
    "SELECT book_id, title, author, publisher
     FROM books
     WHERE session_id = ?
     ORDER BY title",
    [sid]
  )
else
  books = DB.execute(
    "SELECT book_id, title, author, publisher
     FROM books
     WHERE session_id = ? AND #{column} LIKE ?
     ORDER BY title",
    [sid, "%#{keyword}%"]
  )
end

puts <<~HTML
  <section class="panel">
    <form method="get" action="index.rb">
      <div class="search-options">
        <label>
          <input type="radio" name="column" value="title"
            #{'checked' if column == 'title'}>
          <span>タイトル</span>
        </label>

        <label>
          <input type="radio" name="column" value="author"
            #{'checked' if column == 'author'}>
          <span>作者</span>
        </label>

        <label>
          <input type="radio" name="column" value="publisher"
            #{'checked' if column == 'publisher'}>
          <span>出版社</span>
        </label>
      </div>

      <div class="search-bar">
        <input type="text" name="keyword"
          value="#{h(keyword)}">
        <input type="submit" value="検索">
      </div>

    </form>
  </section>
   
HTML

if books.empty?
  puts '<p class="empty-message">該当する本はありません</p>'
else
  puts <<~HTML
    <table class="book-table">
      <tr>
        <th>タイトル</th>
        <th>作者</th>
        <th>出版社</th>
      </tr>
  HTML

  books.each do |book|
    puts <<~HTML
      <tr>
        <td>#{h(book['title'])}</td>
        <td>#{h(book['author'])}</td>
        <td>#{h(book['publisher'])}</td>
      </tr>
    HTML
  end

  puts "</table>"
end

puts "</section>"

page_end
session.close
