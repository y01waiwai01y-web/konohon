#!/usr/bin/env ruby
# encoding: utf-8
require "sqlite3"
require "fileutils"

DB_DIR = File.join(__dir__, "db")
FileUtils.mkdir_p(DB_DIR)

DB = SQLite3::Database.new(File.join(DB_DIR, "books.db"))
DB.results_as_hash = true
DB.execute("PRAGMA foreign_keys = ON")

DB.execute <<-SQL
  CREATE TABLE IF NOT EXISTS books (
    book_id INTEGER PRIMARY KEY AUTOINCREMENT,
    session_id TEXT NOT NULL,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    publisher TEXT NOT NULL,
    UNIQUE (session_id, title, author, publisher)
  );
SQL
