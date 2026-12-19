# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `to_s(canonical: true)` writes the spec's canonical encoding: every component is percent-encoded except letters, digits, `.`, `-`, `_`, `~` and `:`. So `repository_url=https://npm.example.com` is written `https:%2F%2Fnpm.example.com`, and a Debian epoch stays `@1:2.4.47-2` where `to_s` writes `@1%3A2.4.47-2`. `to_s` without the option keeps the 1.x encoding, and the canonical form matches the expected string of every official build and roundtrip case apart from the listed known failures.
- `Purl.from_ecosystem(ecosystem, package_name, version: nil)` builds a PURL from an ecosyste.ms ecosystem name and full package name, so `Purl.from_ecosystem("maven", "org.hamcrest:hamcrest")` gives `pkg:maven/org.hamcrest/hamcrest` and `Purl.from_ecosystem("go", "github.com/gorilla/mux")` gives `pkg:golang/github.com/gorilla/mux`.
- A release workflow (`.github/workflows/release.yml`) publishes the gem to RubyGems with trusted publishing when a `v*` tag is pushed. It checks the tag matches `Purl::VERSION` then runs the test suite before publishing, so no RubyGems API key is stored in the repository.

### Fixed
- `from_registry_url` splits a pkg.go.dev import path on its last `/`, so `https://pkg.go.dev/github.com/gorilla/mux` gives `pkg:golang/github.com/gorilla/mux` instead of putting the whole path in the name. An `@version` becomes the version, a package directory after it becomes the subpath, a query, fragment or trailing slash is ignored and the path is percent-decoded once.
- `registry_url` for a golang purl with an empty namespace returns `https://pkg.go.dev/fmt` where it returned `https://pkg.go.dev/{namespace}/fmt`, and `registry_url_with_version` for golang includes the version and any subpath, as in `https://pkg.go.dev/github.com/gorilla/mux@v1.8.0` and `https://pkg.go.dev/golang.org/x/net@v0.17.0/html`. Both apply with a custom `base_url:` as well, and golang namespace, name and version segments are percent-encoded.
- `rake spec:verify_types` compares against `purl-spec/purl-types-index.json` from the submodule instead of scraping `PURL-TYPES.rst`, which no longer lists the types. It exits with an error when the spec registers a type missing from `purl-types.json`, and a test makes the same check, with an allowlist for the types the gem has that the spec does not register (bioconductor, clojars, deno, elm and homebrew).
- `ecosystems_api_url` joins a maven namespace and name with `:`, as packages.ecosyste.ms names them, instead of `/`.
- A frozen purl no longer raises `FrozenError` from `to_s`, `==`, `hash`, `valid?` or `validation_errors`, so `Purl.parse("pkg:gem/rails").freeze` and `Ractor.make_shareable` purls can be used as normal.

### Changed
- pypi names are normalized per PEP 503: runs of `-`, `_` and `.` become a single `-`, so `pkg:pypi/zope.interface` reads as `zope-interface`.
- `subpath` returns the normalized subpath that `to_s` writes, so `Purl.parse("pkg:golang/github.com/foo/bar@v1.0.0#../../etc").subpath` gives `etc` where it gave `../../etc`. `.`, `..` and empty segments are removed when the purl is built.
- Empty namespace segments are removed when the purl is built, so `Purl.parse("pkg:generic/a//b/x").namespace` gives `a/b` where it gave `a//b`, and `to_s` writes `pkg:generic/a/b/x`.
- Spaces at the start and end of a subpath are kept, so `Purl.parse("pkg:generic/c#%20a").subpath` gives ` a` where it gave `a`.

### Removed
- The `addressable` runtime dependency. The gem now has no runtime dependencies.

## [2.0.0] - 2026-10-24

### Changed
- A literal `+` is now a plus when parsing, not a space, so versions like `v2.0.0+incompatible` and `1.0.0+build.1` and qualifiers like `git+ssh://...` survive a parse and serialize round trip. `to_s` writes a space as `%20` and a plus as `%2B`. Strings from 1.x that used `+` for a space now read as a plus.
- A `#` after the qualifiers starts the subpath. 1.x wrote qualifier values unencoded, so a 1.x string with a `#` in a qualifier value and no subpath, such as `?download_url=https://x.org/a.tgz#sha`, now reads `sha` as the subpath.
- Type rules from the purl-spec type definitions are reported by `valid?`, `validation_errors` and `validate!` instead of raised by `parse` and `new`, so PURLs from real data that break them can still be parsed. This covers prohibited and required namespaces, permitted characters, required qualifiers such as julia's `uuid`, and cpan module names. maven, swift and composer PURLs without a namespace no longer raise. `purl validate` applies the rules, and `purl parse` lists any broken ones.
- `to_s` writes qualifiers before the subpath (`?arch=x86_64#src/file.erl`). The older `#subpath?qualifiers` order is still accepted when parsing.
- Qualifier values are still written unencoded as in 1.x, except `%`, `+`, `&`, `#` and spaces, which would not survive parsing.
- git PURLs use the host as namespace and the repository path as name (`pkg:git/codeberg.org/forgejo/forgejo`).
- Requires Ruby 3.3 or later.

### Added
- `rake spec:sync_types` copies type rules from the purl-spec type definitions into `purl-types.json`, and a test fails when they drift. Added brew, git, otp, vcpkg, vscode-extension, julia, chrome-extension, bazel, opam and yocto to `purl-types.json`.
- The official purl-spec test suite runs in CI. A case passes when the gem produces an equivalent PURL, since output keeps the 1.x encoding. Three cases that contradict other spec cases or type definitions are listed as known failures.

### Fixed
- Qualifier values containing `?`, such as `repository_url=https://pkgs.alpinelinux.org/packages?branch=edge`, parse instead of being read as part of the name.
- An unencoded npm scope without a version, such as `pkg:npm/@babel/core#lib`, parses instead of raising.
- Malformed percent-encoding such as `%zz` raises `Purl::ParseError` instead of `ArgumentError`.
- Namespaces are decoded once, so a literal `%` written as `%25`, such as `pkg:generic/foo%25FF/bar`, parses and round trips.
- Qualifiers with an empty value, such as `?arch=`, are dropped when parsing, as the spec requires.

## [1.8.1] - 2026-04-13

### Security
- `Lookup` only sends requests over HTTPS to `packages.ecosyste.ms` and `repos.ecosyste.ms`, and `Advisory` only to `advisories.ecosyste.ms`
- Responses larger than 10MB are rejected
- Cached HTTP connections are keyed by scheme, host and port

## [1.8.0] - 2026-04-03

### Changed
- Performance improvements: `purl-types.json` is parsed once and deep-frozen, `known_type?` and namespace-required checks use sets, `to_s` is memoized, supported type lists are cached, parsing skips decoding when a component has no escapes, and `from_registry_url` precomputes its type-hint regexes
- `Lookup` reuses HTTP connections, retries once on a stale connection, and has a `close` method

### Added
- `rake benchmark:hotpaths` and `rake benchmark:memory` tasks

## [1.7.1] - 2026-01-14

### Added
- ecosyste.ms API URL generation for packages and versions
  - `ecosystems_registry` method returns the ecosyste.ms registry name for a PURL type
  - `ecosystems_api_url` method generates the full API URL (version URL if version present, otherwise package URL)
  - `ecosystems_package_api_url` method generates package API URL
  - `ecosystems_version_api_url` method generates version API URL
- New `ecosystems_registry` field in purl-types.json for types where the registry name differs from the registry URL host

## [1.7.0] - 2026-01-02

### Added
- Download URL generation for 18 package ecosystems
  - `download_url` instance method on `PackageURL` for getting artifact download URLs
  - `supports_download_url?` method to check if download URL generation is supported
  - `Purl.download_supported_types` to list all types with download URL support
  - `download` command in CLI for getting download URLs from PURLs
- Supported types: bioconductor, bitbucket, cargo, clojars, cran, elm, gem, github, gitlab, golang, hackage, hex, luarocks, maven, npm, nuget, pub, swift
- Support for `repository_url` qualifier to use custom registries for downloads
- Support for custom base URLs via parameter override

## [1.6.0] - 2025-10-24

### Added
- `advisories` command to CLI for looking up security advisories from advisories.ecosyste.ms API
- `advisories` instance method on `PackageURL` for programmatic advisory retrieval

### Changed
- Updated to PURL specification v1.1

## [1.5.2] - 2025-08-06

### Fixed
- CLI executable runs unconditionally to ensure proper execution when installed as gem

## [1.5.1] - 2025-08-06

### Fixed
- CLI executable not running when installed as gem due to file comparison issue

## [1.5.0] - 2025-08-06

### Added
- `versionless` convenience method to create a PackageURL without version component
- `lookup` command to CLI for fetching package information from ecosyste.ms API with version-specific details
- `Purl::Lookup` class for programmatic package information lookup
- `lookup` instance method on `PackageURL` for convenient package information retrieval
- `Purl::LookupFormatter` class for customizable lookup result formatting
- Package maintainer information display in lookup results

## [1.4.0] - 2025-01-06

### Added
- Command-line interface with parse, validate, convert, url, generate, and info commands plus JSON output support

## [1.3.1] - 2025-08-04

### Fixed
- Remove arbitrary business logic validation, follow PURL spec for namespace requirements

## [1.3.0] - 2025-07-29

### Added
- RFC 6570 URI templates for registry URL generation
- Advanced URL templating capabilities for dynamic registry URL construction

### Enhanced
- Registry URL generation now supports more flexible URL patterns
- Improved templating system for custom registry configurations

## [1.2.0] - 2025-07-27

### Added
- Default registry URLs for 10 additional package types:
  - `golang`: https://pkg.go.dev (Go package discovery site)
  - `luarocks`: https://luarocks.org (Lua package repository)
  - `clojars`: https://clojars.org (Clojure package repository)
  - `elm`: https://package.elm-lang.org (Elm package catalog)
  - `deno`: https://deno.land (Deno module registry)
  - `homebrew`: https://formulae.brew.sh (Homebrew package browser)
  - `bioconductor`: https://bioconductor.org (R bioinformatics packages)
  - `huggingface`: https://huggingface.co (Machine learning models)
  - `swift`: https://swiftpackageindex.com (Swift package index)
  - `conan`: https://conan.io/center (C/C++ package center)

### Enhanced
- Registry configuration support for newly added package types
- Updated test suite to validate all new default registries
- Improved package type coverage with comprehensive registry URL mapping

### Configuration
- Updated `purl-types.json` to version 1.2.0 with enhanced registry configurations
- Added specialized registry handling for Go's unique import path structure

## [1.1.2] - 2025-07-25

### Added
- Comprehensive benchmarking rake tasks for performance analysis
  - `rake benchmark:parse` - PURL parsing performance benchmarks
  - `rake benchmark:types` - Package type parsing comparison
  - `rake benchmark:registry` - Registry URL generation benchmarks
  - `rake benchmark:all` - Run all benchmarks

### Improved
- **26% improvement in parsing throughput** (~175K PURLs/second)
- **8% improvement in string conversion performance** (~315K conversions/second)
- **7% improvement in object creation** (~280K objects/second)
- Optimized string operations in parse method with conditional regex application
- Reduced string allocations in `to_s` method using array joining
- Cached compiled regexes with `.freeze` for better performance
- Lower memory allocation pressure in high-throughput scenarios

## [1.1.1] - 2025-07-25

### Added
- Comprehensive RDoc documentation for all classes and methods
- RDoc task in Rakefile with proper configuration
- API documentation link in README

### Fixed
- Add bigdecimal gem dependency to resolve potential loading issues
- Improve JSON schema loading error handling

## [1.1.0] - 2025-07-25

### Added
- JSON schema validation for configuration files (`purl-types.json` and `test-suite-data.json`)
- New rake tasks: `spec:validate_schemas` and `spec:validate_examples`
- Examples for all package types in configuration
- Default registry URLs for package types
- Enhanced reverse parsing support for additional package types
- `with` method for creating modified PURL objects (immutable pattern)
- FUNDING.yml for project sponsorship support

### Enhanced
- Improved README documentation with custom registry examples
- Enhanced test coverage for new functionality
- Better compliance test output formatting
- Comprehensive package type examples and validation

### Documentation
- Updated documentation to remove emoji and enhance readability
- Added comprehensive examples for custom registry usage
- Enhanced API documentation throughout

## [1.0.0] - 2025-01-24

### Added
- 🎯 Comprehensive PURL parsing and validation with all 32 official package types
- 🔥 Namespaced error handling with contextual information (`InvalidSchemeError`, `InvalidTypeError`, `ValidationError`, etc.)
- 🔄 Bidirectional registry URL conversion - generate registry URLs from PURLs and parse PURLs from registry URLs
- 🌐 Registry URL generation for 13+ package ecosystems (npm, gem, maven, pypi, cargo, golang, etc.)
- 🎨 Rails-style route patterns for registry URL templates
- 📋 Type-specific validation for conan, cran, and swift packages
- 🤝 Cross-language compatibility with JSON-based configuration in `purl-types.json`
- 📊 69.5% compliance with official PURL specification test suite (41/59 tests passing)
- 🛠️ Comprehensive rake tasks for spec compliance testing and type management
- 📚 Full documentation and usage examples

### Features
- Parse PURL strings with full component extraction (type, namespace, name, version, qualifiers, subpath)
- Create PURL objects programmatically with validation
- Generate registry URLs for supported package types
- Reverse parse registry URLs back to PURL objects
- Query package type information and capabilities
- Validate PURLs according to type-specific rules
- Support for all official PURL types from the specification

### Supported Package Types
- **Registry URL Generation (13 types):** cargo, cocoapods, composer, conda, gem, golang, hex, maven, npm, nuget, pub, pypi, swift
- **Reverse Parsing (6 types):** cargo, gem, golang, maven, npm, pypi
- **All 32 Official Types:** alpm, apk, bitbucket, bitnami, cargo, cocoapods, composer, conan, conda, cpan, cran, deb, docker, gem, generic, github, golang, hackage, hex, huggingface, luarocks, maven, mlflow, npm, nuget, oci, pub, pypi, qpkg, rpm, swid, swift

### Development Tools
- `rake spec:update` - Fetch latest test cases from official PURL spec repository
- `rake spec:compliance` - Run compliance tests against official test suite
- `rake spec:types` - Show information about all PURL types and their support
- `rake spec:verify_types` - Verify types list against official specification
- `rake spec:debug` - Show detailed info about failing test cases

### Major Release - Production Ready
This marks the first major release of the Purl gem, indicating API stability and production readiness. The library provides comprehensive PURL parsing with better error handling and more features than existing PURL libraries for Ruby, including bidirectional registry URL conversion and cross-language JSON configuration compatibility.
