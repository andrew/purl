# frozen_string_literal: true

require_relative "test_helper"

class TestFromEcosystem < Minitest::Test
  # Cases from ecosyste-ms/advisories#1173 and ecosyste-ms/repos#1251
  CASES = [
    ["maven", "org.apache.logging.log4j:log4j-core", "pkg:maven/org.apache.logging.log4j/log4j-core"],
    ["maven", "org.hamcrest:hamcrest", "pkg:maven/org.hamcrest/hamcrest"],
    ["go", "github.com/gorilla/mux", "pkg:golang/github.com/gorilla/mux"],
    ["npm", "@babel/core", "pkg:npm/%40babel/core"],
    ["npm", "lodash", "pkg:npm/lodash"],
    ["packagist", "symfony/http-kernel", "pkg:composer/symfony/http-kernel"],
    ["hex", "phoenix", "pkg:hex/phoenix"],
    ["pub", "http", "pkg:pub/http"],
    ["actions", "actions/checkout", "pkg:githubactions/actions/checkout"],
    ["swift", "github.com/vapor/vapor", "pkg:swift/github.com/vapor/vapor"],
    ["swiftpm", "github.com/vapor/vapor", "pkg:swift/github.com/vapor/vapor"],
    ["rubygems", "rails", "pkg:gem/rails"],
    ["homebrew", "wget", "pkg:brew/wget"],
    ["elpa", "magit", "pkg:melpa/magit"],
    ["pypi", "requests", "pkg:pypi/requests"],
    ["cargo", "serde", "pkg:cargo/serde"],
    ["nuget", "Newtonsoft.Json", "pkg:nuget/Newtonsoft.Json"],
    ["docker", "library/nginx", "pkg:docker/library/nginx"],
    ["docker", "ghcr.io/owner/image", "pkg:docker/ghcr.io/owner/image"],
    ["docker", "nginx", "pkg:docker/nginx"],
    ["elm", "elm/core", "pkg:elm/elm%2Fcore"],
    ["clojars", "org.clojure/clojure", "pkg:clojars/org.clojure%2Fclojure"]
  ].freeze

  CASES.each do |ecosystem, package_name, expected|
    define_method("test_#{ecosystem}_#{package_name.gsub(/\W/, "_")}") do
      assert_equal expected, Purl.from_ecosystem(ecosystem, package_name).to_s
    end
  end

  def test_examples_from_issue
    assert_equal "pkg:maven/org.hamcrest/hamcrest@2.2",
      Purl.from_ecosystem("maven", "org.hamcrest:hamcrest", version: "2.2").to_s
    assert_equal "pkg:golang/github.com/gorilla/mux",
      Purl.from_ecosystem("go", "github.com/gorilla/mux").to_s
  end

  def test_returns_package_url_with_components
    purl = Purl.from_ecosystem("go", "golang.org/x/net", version: "v0.17.0")
    assert_instance_of Purl::PackageURL, purl
    assert_equal "golang", purl.type
    assert_equal "golang.org/x", purl.namespace
    assert_equal "net", purl.name
    assert_equal "v0.17.0", purl.version
  end

  def test_npm_scoped_with_version
    assert_equal "pkg:npm/%40babel/core@7.20.0",
      Purl.from_ecosystem("npm", "@babel/core", version: "7.20.0").to_s
  end

  def test_go_major_version_suffix
    assert_equal "pkg:golang/github.com/go-chi/chi/v5@v5.0.10",
      Purl.from_ecosystem("go", "github.com/go-chi/chi/v5", version: "v5.0.10").to_s
  end

  def test_name_without_separator_has_no_namespace
    purl = Purl.from_ecosystem("npm", "lodash")
    assert_nil purl.namespace
    assert_equal "lodash", purl.name
  end

  def test_maven_splits_on_colon_only
    purl = Purl.from_ecosystem("maven", "com.example.group:artifact")
    assert_equal "com.example.group", purl.namespace
    assert_equal "artifact", purl.name
  end

  def test_unsplit_type_keeps_slash_in_name
    purl = Purl.from_ecosystem("pypi", "a/b")
    assert_nil purl.namespace
    assert_equal "a/b", purl.name
  end

  def test_ecosystem_name_is_case_insensitive
    assert_equal "pkg:golang/github.com/gorilla/mux", Purl.from_ecosystem("Go", "github.com/gorilla/mux").to_s
    assert_equal "pkg:gem/rails", Purl.from_ecosystem(:rubygems, "rails").to_s
  end

  def test_purl_type
    assert_equal "golang", Purl::EcosystemsURL.purl_type("go")
    assert_equal "composer", Purl::EcosystemsURL.purl_type("packagist")
    assert_equal "npm", Purl::EcosystemsURL.purl_type("npm")
  end

  def test_round_trips_through_parse
    CASES.each do |ecosystem, package_name, _|
      built = Purl.from_ecosystem(ecosystem, package_name, version: "1.0.0")
      parsed = Purl.parse(built.to_s)
      assert_equal [built.type, built.namespace, built.name, "1.0.0"],
        [parsed.type, parsed.namespace, parsed.name, parsed.version], built.to_s
    end
  end

  def test_empty_package_name_raises
    assert_raises(Purl::ValidationError) { Purl.from_ecosystem("npm", "") }
  end

  def test_unknown_ecosystem_raises
    assert_raises(Purl::InvalidTypeError) { Purl.from_ecosystem("nixpkgs", "hello") }
    assert_raises(Purl::InvalidTypeError) { Purl.from_ecosystem("alpine", "xfwm4") }
    assert_raises(Purl::InvalidTypeError) { Purl.from_ecosystem("openvsx", "sr-tream/clang-tidy") }
  end

  def test_namespaced_type_without_split_rule_raises
    assert_raises(Purl::InvalidTypeError) { Purl.from_ecosystem("huggingface", "google-bert/bert-base-uncased") }
    assert_raises(Purl::InvalidTypeError) { Purl.from_ecosystem("huggingface", "bert-base-uncased") }
  end

  def test_maven_ecosystems_package_api_url_uses_colon
    purl = Purl.from_ecosystem("maven", "org.hamcrest:hamcrest")
    assert purl.ecosystems_package_api_url.end_with?("org.hamcrest%3Ahamcrest"), purl.ecosystems_package_api_url
  end

  def test_blank_ecosystem_raises
    assert_raises(Purl::InvalidTypeError) { Purl.from_ecosystem("", "rails") }
    assert_raises(Purl::InvalidTypeError) { Purl.from_ecosystem(nil, "rails") }
    assert_raises(Purl::InvalidTypeError) { Purl.from_ecosystem("  ", "rails") }
  end
end
