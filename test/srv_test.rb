require "minitest/autorun"
require "net/http"
require_relative "../srv"

# RedirectServer のテスト。空いているポートで実際にサーバーを立てて確かめる。
class RedirectServerTest < Minitest::Test
  # サーバーを別スレッドで立てる。
  #
  # 戻り値:: なし
  def setup
    @server = RedirectServer.build(port: 0, Logger: WEBrick::Log.new(File::NULL), AccessLog: [])
    @thread = Thread.new { @server.start }
    @port = @server.config[:Port]
  end

  # サーバーを止める。
  #
  # 戻り値:: なし
  def teardown
    @server.shutdown
    @thread.join
  end

  # トップへのリクエストが、80 番ポートのトップへ 301 でリダイレクトされることを確かめる。
  #
  # 戻り値:: なし
  def test_トップを80番ポートへリダイレクトする
    response = Net::HTTP.get_response(URI("http://127.0.0.1:#{@port}/"))

    assert_equal "301", response.code
    assert_equal "http://127.0.0.1/", response["Location"]
    assert_equal "no-cache", response["Pragma"]
  end

  # 下の階層へのリクエストも、80 番ポートのトップへリダイレクトされることを確かめる。
  #
  # 戻り値:: なし
  def test_下の階層もトップへリダイレクトする
    response = Net::HTTP.get_response(URI("http://localhost:#{@port}/foo/bar?x=1"))

    assert_equal "301", response.code
    assert_equal "http://localhost/", response["Location"]
  end
end
