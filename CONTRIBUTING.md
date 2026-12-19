# Contributing to Purl

Thank you for your interest in contributing to the Purl Ruby library! This document provides guidelines and information for contributors.

## Code of Conduct

This project and everyone participating in it is governed by our [Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code.

## How to Contribute

### Reporting Issues

Before creating an issue, please:
1. Search existing issues to avoid duplicates
2. Use the latest version of the gem
3. Provide a clear, descriptive title
4. Include steps to reproduce the issue
5. Share relevant code examples or error messages

### Suggesting Enhancements

Enhancement suggestions are welcome! Please:
1. Check if the enhancement is already requested
2. Explain the use case and expected behavior
3. Consider if it fits the project's scope
4. Be willing to help implement if accepted

### Pull Requests

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b my-new-feature`)
3. **Make** your changes following our coding standards
4. **Add** tests for your changes
5. **Ensure** all tests pass (`rake test`)
6. **Run** the full test suite including compliance tests
7. **Commit** your changes with clear, descriptive messages
8. **Push** to your branch (`git push origin my-new-feature`)
9. **Create** a Pull Request with a clear description

## Development Setup

### Prerequisites

- Ruby 3.3 or higher
- Bundler gem

### Setup

```bash
git clone https://github.com/package-url/purl-ruby.git
cd purl-ruby
bundle install
```

### Running Tests

```bash
# Run all tests
rake test

# Run PURL specification compliance tests
rake spec:compliance

# Validate PURL examples
rake spec:validate_examples

# Show all available tasks
rake -T
```

### Coding Standards

- Follow Ruby best practices and conventions
- Use meaningful variable and method names
- Add documentation for public methods
- Keep methods focused and concise
- Follow the existing code style

### Testing Requirements

All contributions must include appropriate tests:

- **Unit tests** for new functionality
- **Integration tests** for feature interactions
- **Compliance tests** must continue to pass
- **Example validation** for any new PURL examples

### Documentation

- Update the README.md if adding new features
- Add inline documentation for complex methods
- Update CHANGELOG.md following the format
- Include examples in documentation

## Project Structure

```
├── lib/
│   ├── purl.rb              # Main module
│   └── purl/
│       ├── errors.rb        # Error classes
│       ├── package_url.rb   # Core PURL parsing
│       └── registry_url.rb  # Registry URL handling
├── test/                    # Test files
├── purl-spec/               # Official specification submodule (schemas and test cases)
└── purl-types.json         # Package types configuration
```

## Adding New Package Types

To add support for a new package type:

1. **Add type definition** to `purl-types.json`
2. **Include examples** from the official specification
3. **Add registry configuration** if applicable
4. **Update tests** to verify the new type
5. **Run validation** to ensure compliance

## JSON Schema Updates

When modifying `purl-types.json`:

1. **Run the tests**: `rake test` validates the type list against the schema in `purl-spec/schemas/`
2. **Test examples** are valid: `rake spec:validate_examples`

## PURL Specification Compliance

This library is tested against the official PURL specification test suite in the `purl-spec` submodule. Cases that contradict other spec cases or the type definitions are listed in `KNOWN_FAILURES` in `test/test_purl_spec_compliance.rb`:

- All changes must maintain compliance
- Run `rake spec:compliance` before submitting
- New features should align with the spec
- Report spec issues upstream when discovered

## Release Process

Releases are handled by maintainers and published by GitHub Actions with [RubyGems trusted publishing](https://guides.rubygems.org/trusted-publishing/), so no API key is needed:

1. Update the version in `lib/purl/version.rb`
2. Move the `Unreleased` entries in `CHANGELOG.md` under the new version
3. Run `bundle install` so `Gemfile.lock` picks up the new version, then commit and push to `main`
4. Tag the release and push the tag:

   ```bash
   git tag v2.0.1
   git push origin v2.0.1
   ```

The [Release workflow](.github/workflows/release.yml) then checks that the tag matches `Purl::VERSION`, runs the test suite and publishes the gem. If the tag and version differ, the workflow fails before anything is published.

The trusted publisher is configured once on rubygems.org under the gem's **Trusted publishers** settings, with repository `andrew/purl` and workflow `release.yml`.

## Getting Help

- **Issues**: Use GitHub issues for bugs and feature requests
- **Discussions**: Use GitHub discussions for questions
- **Security**: Follow our [Security Policy](SECURITY.md)

## Recognition

Contributors will be recognized in:
- Git commit history
- CHANGELOG.md for significant contributions
- Project documentation where appropriate

## License

By contributing to Purl, you agree that your contributions will be licensed under the [MIT License](LICENSE).

Thank you for contributing to make Purl better for everyone!