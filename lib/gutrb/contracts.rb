module GutRB
  class GutError < StandardError
    attr_reader :code, :details
    def initialize(code, message, details = {})
      @code = code; @details = details; super("[#{code}] #{message}")
    end
  end

  class Semver
    include Comparable
    attr_reader :major, :minor, :patch
    def initialize(major, minor, patch) = (@major, @minor, @patch = major, minor, patch)
    def self.parse(raw)
      parts = raw.sub(/^v/, "").split("-")[0].split(".")
      raise ArgumentError, "invalid semver: #{raw}" unless parts.length == 3
      new(*parts.map { |p| Integer(p) })
    end
    def <=>(other) = [major, minor, patch] <=> [other.major, other.minor, other.patch]
    def to_s = "#{major}.#{minor}.#{patch}"
  end

  class BackoffPolicy
    def initialize(base_ms: 100, max_ms: 10_000, multiplier: 2.0)
      @base_ms = base_ms; @max_ms = max_ms; @multiplier = multiplier
    end
    def delay_for_attempt(attempt)
      raise ArgumentError, "attempt must be >= 0" if attempt < 0
      [@max_ms, (@base_ms * (@multiplier ** attempt)).to_i].min
    end
  end

  class SemanticInputCache
    def initialize = (@store = {})
    def self.key_for(ns, payload) = "#{ns}:#{Digest::SHA256.hexdigest(payload.to_s)[0, 16]}"
    def resolve(ns, payload, &block)
      k = self.class.key_for(ns, payload)
      @store.key?(k) ? @store[k] : (@store[k] = block.call)
    end
  end

  class ModelRegistry
    def initialize = (@models = {})
    def register(id, meta) = (@models[id] = meta.dup)
    def get(id) = @models[id]
    def list_ids = @models.keys.sort
  end

  class MemoryStorage
    def initialize = (@objects = {})
    def put(key, data)
      norm = UrlConcepts.normalize_storage_path(key)
      @objects[norm] = data; norm
    end
    def get(key) = @objects[UrlConcepts.normalize_storage_path(key)]
    def delete(key) = !@objects.delete(UrlConcepts.normalize_storage_path(key)).nil?
  end

  CapabilityContract = Struct.new(:capability_id, :version, :scopes, keyword_init: true)
  InvocationContract = Struct.new(:target_app, :capability_id, :payload, keyword_init: true)
  ApiDefinition = Struct.new(:id, :category, :description, :handler, keyword_init: true)

  def self.generate_id(prefix = "id", bytes_len = 8) = "#{prefix}_#{SecureRandom.hex(bytes_len)}"
  def self.define_api(id:, category:, description:, &handler) = ApiDefinition.new(id: id, category: category, description: description, handler: handler)
end
