require "webrick"

# どのパスへのリクエストも、同じホストの 80 番ポートのトップへ恒久的にリダイレクトする HTTP サーバー。
module RedirectServer
  # リダイレクトするサーバーを作る。
  #
  # port:: 待ち受けるポート (0 なら空いているポート)
  # bind_address:: 待ち受けるアドレス
  # options:: WEBrick::HTTPServer に渡すその他の設定 (Logger など)
  # 戻り値:: WEBrick::HTTPServer
  def self.build(port: 3000, bind_address: "127.0.0.1", **options)
    server = WEBrick::HTTPServer.new(BindAddress: bind_address, Port: port, DocumentRoot: ".", **options)
    server.mount_proc("/") do |req, res|
      res["Pragma"] = "no-cache"
      res.set_redirect(WEBrick::HTTPStatus::MovedPermanently, "http://#{req.host}/")
    end
    server
  end
end

if $PROGRAM_NAME == __FILE__
  server = RedirectServer.build
  trap("INT") { server.shutdown }
  server.start
end
