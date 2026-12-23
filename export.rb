#!/usr/bin/env ruby
# encoding: utf-8
require "csv"
require_relative "common"

cgi = CGI.new
session = CGI::Session.new(cgi)
sid = session.session_id

books = DB.execute(
  "SELECT title, author, publisher
   FROM books
   WHERE session_id = ?
   ORDER BY title",
  [sid]
)

csv_data = CSV.generate do |csv|
  csv << ["タイトル", "作者", "出版社"]

  books.each do |book|
    csv << [book["title"], book["author"], book["publisher"]]
  end
end

print cgi.header(
  "type" => "text/csv",
  "charset" => "UTF-8",
  "content-disposition" => 'attachment; filename="books.csv"'
)

print csv_data

session.close