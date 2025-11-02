# frozen_string_literal: true

require "parse-css"

module LiveStyle
  class CSSModule
    class << self
      def parse(namespace, source)
        ast = ParseCSS.parse(source)

        class_names = Set.new.tap do |class_names|
          each_rule(ast) do |rule|
            class_names.merge(extract_class_names(rule))
          end
        end

        new(class_names)
      end

      private

      def extract_class_names(rule)
        [].tap do |class_names|
          rule["prelude"].each_cons(2) do |first, second|
            if first["type"] == "DELIM" && first["value"] == "." && second["type"] == "IDENT"
              class_names << second["value"]
            end
          end
        end
      end

      def each_rule(ast, &block)
        return to_enum(__method__, namespace, ast) unless block_given?

        ast.each do |rule|
          next unless rule["type"] == "QUALIFIED-RULE"
          yield rule

          each_rule(rule["rules"], &block)
        end
      end
    end

    attr_reader :class_names

    def initialize(class_names)
      @class_names = class_names
    end
  end
end
