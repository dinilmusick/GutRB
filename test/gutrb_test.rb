require "minitest/autorun"
require "gutrb"

class GutRBTest < Minitest::Test
  def test_all
    assert GutRB::JsonConcepts.json_value?({ "a" => [1, true, nil, "x"] })
    refute GutRB::JsonConcepts.json_value?(Float::NAN)
    assert_equal({ "k" => 1 }, GutRB::JsonConcepts.parse_json('{"k":1}'))
    assert_equal({ ok: false }, GutRB::JsonConcepts.try_parse_json("bad", { ok: false }))
    assert_includes GutRB::JsonConcepts.stringify_json({ a: 1 }, pretty: true), '"a": 1'
    assert GutRB::StringConcepts.blank?("  ")
    assert GutRB::StringConcepts.email?("dev@skipo.io")
    assert_equal "helloWorldTest", GutRB::StringConcepts.camel_case("hello_world-test")
    assert_equal "hello-world", GutRB::StringConcepts.kebab_case("helloWorld")
    assert_equal "hello_world", GutRB::StringConcepts.snake_case("helloWorld")
    assert_equal "ab...", GutRB::StringConcepts.truncate("abcdef", 5)
    assert_equal [0, 1, "a"], GutRB::CollectionConcepts.compact_items([0, 1, nil, "", false, "a"])
    assert_equal [[1, 2], [3]], GutRB::CollectionConcepts.chunk_items([1, 2, 3], 2)
    assert_equal 10, GutRB::CollectionConcepts.clamp(15, 0, 10)
    assert_equal "a/c.txt", GutRB::UrlConcepts.normalize_storage_path("/a/b/../c.txt")
    assert_equal "https://api.skipo.io/v1/ping", GutRB::UrlConcepts.resolve_trusted_api_url("https://api.skipo.io", "/v1/ping", ["api.skipo.io"])
    assert_raises(ArgumentError) { GutRB::UrlConcepts.resolve_trusted_api_url("https://evil.com", "/x", ["api.skipo.io"]) }
    u = GutRB::UrlConcepts.set_query_param("https://skipo.io?a=1", "b", "2")
    assert_equal "2", GutRB::UrlConcepts.get_query_param(u, "b")
    assert_operator GutRB::Semver.parse("1.2.3"), :<, GutRB::Semver.parse("v1.3.0")
    assert_equal 400, GutRB::BackoffPolicy.new.delay_for_attempt(2)
    assert GutRB.generate_id("usr").start_with?("usr_")
    api = GutRB.define_api(id: "echo", category: "core", description: "Echo") { |p| p[:x] }
    assert_equal 7, api.handler.call({ x: 7 })
    st = GutRB::MemoryStorage.new; st.put("/docs/hi.txt", "hi")
    assert_equal "hi", st.get("docs/hi.txt")
    assert st.delete("docs/hi.txt")
  end
end
