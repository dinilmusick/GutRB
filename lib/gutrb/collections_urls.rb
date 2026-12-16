module GutRB
  module CollectionConcepts
    module_function
    def compact_items(items) = items.reject { |x| x.nil? || x == "" || x == false }
    def unique_items(items) = items.uniq
    def chunk_items(items, size)
      raise ArgumentError, "size must be > 0" if size <= 0
      items.each_slice(size).to_a
    end
    def flatten_once(items) = items.flatten(1)
    def last_item(items) = items.last
    def has_own?(obj, key) = obj.is_a?(Hash) && obj.key?(key)
    def pick(obj, keys) = obj.select { |k, _| keys.include?(k) }
    def omit(obj, keys) = obj.reject { |k, _| keys.include?(k) }
    def plain_object?(v) = v.is_a?(Hash)
    def finite_number?(v) = v.is_a?(Numeric) && (!v.is_a?(Float) || v.finite?)
    def clamp(v, min_v, max_v)
      raise ArgumentError, "min_v must be <= max_v" if min_v > max_v
      v.clamp(min_v, max_v)
    end
    def in_range?(v, min_v, max_v) = v >= min_v && v <= max_v
    def round_to(v, decimals = 0) = v.round(decimals)
    def sum_numbers(vals) = vals.sum(0.0)
  end

  module UrlConcepts
    module_function
    def normalize_storage_path(raw)
      cleaned = raw.to_s.tr("\\", "/").strip
      raise ArgumentError, "storage path cannot be empty" if cleaned.empty?
      parts = []
      cleaned.split("/").each do |seg|
        next if seg.empty? || seg == "."
        if seg == ".."
          raise ArgumentError, "unsafe storage path" if parts.empty?
          parts.pop
        else
          parts << seg
        end
      end
      raise ArgumentError, "unsafe storage path" if parts.empty?
      parts.join("/")
    end
    def encode_safe_path_segments(raw)
      normalize_storage_path(raw).split("/").map { |s| URI.encode_www_form_component(s).gsub("+", "%20") }.join("/")
    end
    def url?(v)
      u = URI.parse(v)
      %w[http https].include?(u.scheme) && !u.host.to_s.empty?
    rescue StandardError
      false
    end
    def join_url(base, *parts)
      res = base.sub(%r{/+$}, "")
      parts.each do |pt|
        s = pt.to_s.gsub(%r{^/+|/+$}, "")
        res = "#{res}/#{s}" unless s.empty?
      end
      res
    end
    def resolve_trusted_api_url(base_url, path, allowed_hosts = nil)
      u = URI.parse(base_url)
      raise ArgumentError, "invalid base_url" unless %w[http https].include?(u.scheme) && u.host
      if allowed_hosts && !allowed_hosts.include?(u.host)
        raise ArgumentError, "untrusted host: #{u.host}"
      end
      join_url(base_url, path)
    end
    def get_query_param(url, key)
      q = URI.parse(url).query
      return nil unless q
      vals = CGI.parse(q)[key]
      vals&.first
    end
    def set_query_param(url, key, val)
      u = URI.parse(url)
      params = u.query ? CGI.parse(u.query) : {}
      params[key] = [val.to_s]
      u.query = URI.encode_www_form(params.flat_map { |k, vs| vs.map { |v| [k, v] } })
      u.to_s
    end
  end
end
