#!/usr/bin/env ruby
# encoding: utf-8
require "cgi"
require "cgi/session"
require_relative "database"

def start_app
  cgi = CGI.new
  session = CGI::Session.new(cgi)
  print cgi.header("type" => "text/html", "charset" => "UTF-8")
  [cgi, session, session.session_id]
end

def h(value)
  CGI.escapeHTML(value.to_s)
end

def page_start(title)
  puts <<~HTML
                      <!DOCTYPE html>
                      <html lang="ja">
                      <head>
                        <meta charset="UTF-8">
                        <meta name="viewport" content="width=device-width, initial-scale=1">
                        <title>#{h(title)} - この本持ってたっけ</title>

<style>
  * {
    box-sizing: border-box;
  }

  body {
    margin: 0;
    background: #f4f6f3;
    color: #324851;
    font-family: sans-serif;
    line-height: 1.6;
  }

  header {
    background: #34675C;
    color: white;
    padding: 22px 30px;
  }

  .header-inner {
    max-width: 1000px;
    margin: 0 auto;
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
  }

  header h1 {
    margin: 0;
    font-size: 24px;
    color:#FFFFFF;
  }

  header p {
    margin: 3px 0 0;
    color: #c5d8d2;
    font-size: 13px;
  }

  .nav {
    display: flex;
    gap: 10px;
    flex-wrap: wrap;
  }

  .nav a {
    color: white;
    text-decoration: none;
    border: 1px solid #7DA3A1;
    border-radius: 6px;
    padding: 8px 13px;
    font-size: 14px;
  }


  main {
    max-width: 1000px;
    margin: 35px auto;
    padding: 0 20px;
  }

  .page-title {
    margin: 0 0 22px;
    font-size: 23px;
    color: #324851;
  }

  .panel {
    background: white;
    border-radius: 10px;
    padding: 25px;
    margin-bottom: 25px;
    box-shadow: 0 2px 8px rgba(52, 103, 92, 0.08);
  }

  .panel h3 {
    margin-top: 0;
    color: #324851;
  }

  .search-label {
    display: block;
    margin-bottom: 9px;
    font-weight: bold;
    font-size: 14px;
  }

  .search-options {
    display: flex;
    gap: 10px;
    margin-bottom: 15px;
  }

  .search-options label {
    flex: 1;
    cursor: pointer;
    text-align: center;
  }

  .search-options input {
    display: none;
  }

  .search-options span {
    display: block;
    padding: 10px;
    border: 1px solid #cbdad5;
    border-radius: 6px;
    background: #f4f8f5;
    color: #34675C;
  }

  .search-options input:checked + span {
    background: #34675C;
    color: white;
    border-color: #34675C;
  }

  .search-bar {
    display: flex;
    gap: 10px;
  }

  input[type="text"],
  textarea {
    width: 100%;
    padding: 11px 13px;
    border: 1px solid #cbdad5;
    border-radius: 6px;
    font-size: 15px;
    font-family: inherit;
    color: #34675C;
  }

  input[type="text"]:focus,
  textarea:focus {
    outline: none;
    border-color: #7DA3A1;
  }

  button,
  input[type="submit"],
  input[type="reset"] {
    border: none;
    border-radius: 6px;
    padding: 11px 20px;
    background: #34675C;
    color: white;
    font-size: 14px;
    cursor: pointer;
  }



  .search-bar input[type="text"] {
    flex: 1;
    min-width: 0;
  }

  .clear-link {
    display: inline-block;
    margin-top: 12px;
    color: #7DA3A1;
    font-size: 13px;
  }

  .count {
    color: #7DA3A1;
    font-size: 14px;
    margin-bottom: 12px;
  }

  .book-table {
    width: 100%;
    border-collapse: collapse;
    font-size: 14px;
  }

  .book-table th,
  .book-table td {
    padding: 13px 15px;
    border-bottom: 1px solid #dce8e2;
    text-align: left;
  }

  .book-table th {
    background: #eaf1e9;
    color: #34675C;
  }


  .book-table th:first-child,
  .book-table td:first-child {
    width: 38%;
  }

  .form-group {
    margin-bottom: 20px;
  }

  .form-group label {
    display: block;
    margin-bottom: 7px;
    font-weight: bold;
    font-size: 14px;
  }

  .form-help {
    color: #7DA3A1;
    font-size: 13px;
    margin: 4px 0 8px;
  }

  .message {
    background: #edf5ed;
    border-left: 4px solid #324851;
    padding: 12px 15px;
    margin-bottom: 18px;
    border-radius: 4px;
  }

  .delete-button {
    margin-top: 18px;
    background: #34675C !important;
  }

  .empty-message {
    color: #7DA3A1;
    padding: 15px 0;
  }

  footer {
    text-align: center;
    color: #7DA3A1;
    font-size: 12px;
    padding: 25px;
  }

  @media (max-width: 650px) {
    .header-inner {
      align-items: flex-start;
      flex-direction: column;
    }

    main {
      margin-top: 22px;
      padding: 0 12px;
    }

    .panel {
      padding: 17px;
    }

    .search-options {
      gap: 5px;
    }

    .search-options span {
      padding: 9px 3px;
      font-size: 13px;
    }

    .book-table th,
    .book-table td {
      padding: 9px 7px;
      font-size: 12px;
    }
  }
</style>

    

      
    </head>

    <body>
      <header>
        <div class="header-inner">
          <div>
            <h1 style="text-align: center;">この本持ってたっけ</h1>
          </div>

          <nav class="nav">
            <a href="index.rb">一覧</a>
            <a href="add.rb">追加</a>
            <a href="delete.rb">削除</a>
            <a href="export.rb">保存</a>
             <a href="import.rb">読込</a>
          </nav>
        </div>
      </header>

      <main>
        <h2 class="page-title">#{h(title)}</h2>
       HTML
end
