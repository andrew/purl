# frozen_string_literal: true

module Purl
  class EcosystemsURL
    API_BASE = "https://packages.ecosyste.ms/api/v1"

    # ecosyste.ms ecosystem names that differ from their purl type.
    ECOSYSTEM_PURL_TYPES = {
      "actions" => "githubactions",
      "elpa" => "melpa",
      "go" => "golang",
      "homebrew" => "brew",
      "packagist" => "composer",
      "rubygems" => "gem",
      "swiftpm" => "swift"
    }.freeze

    # Purl types whose ecosyste.ms package name carries the namespace.
    NAMESPACE_SEPARATORS = {
      "maven" => ":",
      "npm" => "/",
      "composer" => "/",
      "golang" => "/",
      "githubactions" => "/",
      "swift" => "/",
      "docker" => "/"
    }.freeze

    # elm and clojars names are not split, but a namespaced purl still joins with "/".
    API_NAMESPACE_SEPARATORS = NAMESPACE_SEPARATORS.merge("elm" => "/", "clojars" => "/").freeze

    def self.purl_type(ecosystem)
      key = ecosystem.to_s.strip.downcase
      ECOSYSTEM_PURL_TYPES.fetch(key, key)
    end

    def self.from_ecosystem(ecosystem, package_name, version: nil)
      type = purl_type(ecosystem)
      if type.empty?
        raise InvalidTypeError.new("Ecosystem cannot be blank", component: :type, value: ecosystem)
      end
      unless ECOSYSTEM_PURL_TYPES.value?(type) || Purl.known_type?(type)
        raise InvalidTypeError.new("No purl type known for ecosystem #{ecosystem.inspect}", component: :type, value: ecosystem)
      end

      namespace = nil
      name = package_name.to_s

      separator = NAMESPACE_SEPARATORS[type]
      if separator
        if (index = name.rindex(separator))
          namespace = name[0...index]
          name = name[(index + 1)..]
        end
      elsif namespace_unsplittable?(type, name)
        raise InvalidTypeError.new("Cannot split a #{type} package name into namespace and name", component: :type, value: ecosystem)
      end

      PackageURL.new(type: type, namespace: namespace, name: name, version: version)
    end

    def self.namespace_unsplittable?(type, name)
      case Purl.type_config(type)&.dig("namespace_requirement")
      when "required" then true
      when "optional" then name.include?("/")
      else false
      end
    end
    private_class_method :namespace_unsplittable?

    def self.registry_name(purl)
      new(purl).registry_name
    end

    def self.api_url(purl)
      new(purl).api_url
    end

    def self.package_api_url(purl)
      new(purl).package_api_url
    end

    def self.version_api_url(purl)
      new(purl).version_api_url
    end

    def initialize(purl)
      @purl = purl.is_a?(PackageURL) ? purl : PackageURL.parse(purl.to_s)
    end

    def registry_name
      # Check for explicit ecosystems_registry in config first
      type_config = Purl.type_config(@purl.type)
      return type_config["ecosystems_registry"] if type_config&.dig("ecosystems_registry")

      # Fall back to extracting host from registry_url
      return nil unless @purl.supports_registry_url?

      host = URI.parse(@purl.registry_url).host
      host.sub(/^www\./, "")
    rescue URI::InvalidURIError, RegistryError
      nil
    end

    def api_url
      @purl.version ? version_api_url : package_api_url
    end

    def package_api_url
      registry = registry_name
      return nil unless registry

      name = package_name_for_api
      "#{API_BASE}/registries/#{registry}/packages/#{encode_path_segment(name)}"
    end

    def version_api_url
      registry = registry_name
      return nil unless registry
      return nil unless @purl.version

      name = package_name_for_api
      "#{API_BASE}/registries/#{registry}/packages/#{encode_path_segment(name)}/versions/#{encode_path_segment(@purl.version)}"
    end

    private

    def package_name_for_api
      separator = API_NAMESPACE_SEPARATORS[@purl.type.downcase]
      if @purl.namespace && separator
        "#{@purl.namespace}#{separator}#{@purl.name}"
      else
        @purl.name
      end
    end

    def encode_path_segment(str)
      URI.encode_www_form_component(str)
    end

    attr_reader :purl
  end

  class PackageURL
    def ecosystems_registry
      EcosystemsURL.registry_name(self)
    end

    def ecosystems_api_url
      EcosystemsURL.api_url(self)
    end

    def ecosystems_package_api_url
      EcosystemsURL.package_api_url(self)
    end

    def ecosystems_version_api_url
      EcosystemsURL.version_api_url(self)
    end
  end
end
