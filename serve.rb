#!/usr/bin/env ruby
# encoding: utf-8
#
# Serve 'let me see...' with WEBrick for local testing.
#
#   ruby serve.rb
#   PORT=9000 BIND=0.0.0.0 ruby serve.rb
#
begin
  require 'webrick'
rescue LoadError
  abort "webrick が見つかりません。'gem install webrick' を実行してください。"
end
require 'rbconfig'

ROOT = File.expand_path(__dir__)
PORT = (ENV['PORT'] || 8000).to_i
BIND = ENV['BIND'] || '127.0.0.1'

unless File.exist?(File.join(ROOT, 'letmesee.conf'))
  abort <<~MSG
    letmesee.conf がありません。letmesee.conf.sample を letmesee.conf に
    コピーして @dictlist などを設定してから実行してください。
  MSG
end

# Redirect the document root to index.rb while still serving static files
# (theme CSS, logo.png, README, ...).
class RootServlet < WEBrick::HTTPServlet::FileHandler
  def service(req, res)
    if req.path == '/'
      target = '/index.rb'
      target += "?#{req.query_string}" if req.query_string && !req.query_string.empty?
      res.set_redirect(WEBrick::HTTPStatus::Found, target)
    else
      super
    end
  end
end

server = WEBrick::HTTPServer.new(
  BindAddress: BIND,
  Port: PORT,
  DocumentRoot: ROOT,
  DirectoryIndex: [],
  CGIInterpreter: RbConfig.ruby,
  Logger: WEBrick::Log.new($stderr, WEBrick::Log::INFO),
  AccessLog: [[$stderr, WEBrick::AccessLog::COMMON_LOG_FORMAT]]
)

server.mount('/index.rb', WEBrick::HTTPServlet::CGIHandler,
             File.join(ROOT, 'index.rb'))
server.mount('/', RootServlet, ROOT,
             FancyIndexing: false,
             NondisclosureName: ['.ht*', '*~', '.git*', 'letmesee.conf', '*.rb'])

trap('INT') { server.shutdown }
trap('TERM') { server.shutdown }

$stderr.puts "let me see... : http://#{BIND}:#{PORT}/index.rb"
server.start
