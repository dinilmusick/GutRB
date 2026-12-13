# frozen_string_literal: true

module GutRB
  VERSION = "0.1.0"

  module_function

  def invariant(condition, message = "GutRB invariant failed")
    raise ArgumentError, message unless condition
  end

  def normalize_slug(value)
    value.to_s.strip.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-+|-+\z/, "")
  end

  def deep_freeze(obj)
    case obj
    when Hash
      obj.transform_values { |v| deep_freeze(v) }.freeze
    when Array
      obj.map { |v| deep_freeze(v) }.freeze
    else
      obj.freeze
    end
  end
end
