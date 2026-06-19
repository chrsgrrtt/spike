# frozen_string_literal: true
#
# Minimal `Spike`-compatible shim (the slice the DSL uses). Stands in for the
# real `literal` gem — swap `require_relative "spike/literal"` for `require
# "literal"` to test the gem itself against Ractors.
#
# Fields are declared as literal `def`s in app code, e.g.
#   def limit = attribute(:limit, _Integer)
# so ruby-lsp indexes the readers natively (autocomplete + go-to-definition),
# with no rbs/rbi. The reader bodies also hold the types, which is all the
# future TS-client generator needs to reflect on.

module Spike
  class Type
    def nilable? = false
  end

  class ScalarType < Type
    def initialize(klass) = (@klass = klass)
    def coerce(value)
      return value if value.is_a?(@klass)
      case @klass.name
      when "Integer" then Integer(value)
      when "String"  then String(value)
      else value
      end
    end
    def check!(value, name)
      return value if value.is_a?(@klass)
      raise TypeError, "#{name}: expected #{@klass}, got #{value.class}"
    end
  end

  class NilableType < Type
    def initialize(inner) = (@inner = inner)
    def nilable? = true
    def coerce(value) = value.nil? ? nil : @inner.coerce(value)
    def check!(value, name) = value.nil? ? nil : @inner.check!(value, name)
  end

  class ObjectType < Type
    def initialize(klass) = (@klass = klass)
    def coerce(value) = value.is_a?(@klass) ? value : @klass.new(**value)
    def check!(value, name)
      return value if value.is_a?(@klass)
      raise TypeError, "#{name}: expected #{@klass}, got #{value.class}"
    end
  end

  class ArrayType < Type
    def initialize(inner) = (@inner = inner.is_a?(Class) ? ObjectType.new(inner) : inner)
    def coerce(value) = Array(value).map { |e| @inner.coerce(e) }
    def check!(value, name)
      raise TypeError, "#{name}: expected Array, got #{value.class}" unless value.is_a?(Array)
      value.each { |e| @inner.check!(e, name) }
    end
  end

  # Type helpers used INSIDE reader bodies -> instance methods.
  module Types
    def _Integer  = ScalarType.new(Integer)
    def _String   = ScalarType.new(String)
    def _Integer? = NilableType.new(ScalarType.new(Integer))
    def _String?  = NilableType.new(ScalarType.new(String))
    def _Array(t) = ArrayType.new(t)
  end

  class Object
    include Types

    @registry = []
    class << self
      attr_reader :registry
    end

    def self.inherited(subclass)
      super
      Spike::Type.registry << subclass
    end

    # method_added records readers in declaration order (instance_methods(false)
    # does not preserve it), giving stable serialized output.
    def self.method_added(name)
      super
      (@ordered_props ||= []) << name
    end

    def self.property_names = @property_names || @ordered_props || []

    def self.finalize!
      @property_names = (@ordered_props || []).freeze
      freeze
    end

    def self.dump(value)
      case value
      when Spike::Type then value.to_h
      when ::Array         then value.map { |e| dump(e) }
      else value
      end
    end

    def initialize(**attrs)
      @attributes = attrs
      @coerced = {}
      self.class.property_names.each { |name| public_send(name) } # eager validate + coerce
    end

    def to_h
      self.class.property_names.each_with_object({}) do |name, h|
        h[name] = self.class.dump(@coerced[name])
      end
    end

    private

    def attribute(name, type)
      return @coerced[name] if @coerced.key?(name)
      value =
        if @attributes.key?(name) then type.coerce(@attributes[name])
        elsif type.nilable? then nil
        else raise ArgumentError, "missing required property: #{name}"
        end
      type.check!(value, name)
      @coerced[name] = value
    end
  end
end
