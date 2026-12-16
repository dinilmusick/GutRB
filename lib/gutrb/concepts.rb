require "json"
require "uri"
require "cgi"
require "digest"
require "securerandom"

module GutRB
  module JsonConcepts
    module_function
    def json_value?(v)
      case v
      when NilClass, TrueClass, FalseClass, Integer, String then true
      when Float then v.finite?
      when Array then v.all? { |x| json_value?(x) }
      when Hash then v.all? { |k, val| k.is_a?(String) && json_value?(val) }
      else false
      end
    end
    def parse_json(raw) = JSON.parse(raw)
    def try_parse_json(raw, fallback = nil)
      JSON.parse(raw)
    rescue StandardError
      fallback
    end
    def stringify_json(v, pretty: false) = pretty ? JSON.pretty_generate(v) : JSON.generate(v)
  end

  module StringConcepts
    module_function
    def blank?(v) = v.nil? || v.strip.empty?
    def non_blank?(v) = !blank?(v)
    def email?(v) = !v.nil? && v.strip.match?(/\A[^\s@]+@[^\s@]+\.[^\s@]+\z/)
    def starts_with_any?(v, prefixes) = prefixes.any? { |p| v.start_with?(p) }
    def ends_with_any?(v, suffixes) = suffixes.any? { |s| v.end_with?(s) }
    def capitalize_first(v) = v.empty? ? "" : v[0].upcase + v[1..]
    def words(v) = v.gsub(/([a-z0-9])([A-Z])/, '\1 \2').split(/[^a-zA-Z0-9]+/).reject(&:empty?)
    def camel_case(v)
      ws = words(v)
      return "" if ws.empty?
      ws[0].downcase + ws[1..].map(&:capitalize).join
    end
    def kebab_case(v) = words(v).map(&:downcase).join("-")
    def snake_case(v) = words(v).map(&:downcase).join("_")
    def slugify(v) = kebab_case(v)
    def truncate(v, max_len, suffix: "...")
      raise ArgumentError, "max_len must be >= 0" if max_len < 0
      return v if v.length <= max_len
      return suffix[0, max_len] if max_len <= suffix.length
      v[0, max_len - suffix.length] + suffix
    end
    def truncate_words(v, max_words, suffix: "...")
      raise ArgumentError, "max_words must be >= 0" if max_words < 0
      parts = v.split
      parts.length <= max_words ? v : parts[0, max_words].join(" ") + suffix
    end
  end
end
