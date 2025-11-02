# frozen_string_literal: true

require "use_context"

module LiveStyle
  module Base
    def self.included(base)
      base.prepend(Overrides)
      base.include(InstanceMethods)
      base.extend(ClassMethods)
    end
  end

  module ClassMethods
    CSS_MODULE_SIDECAR_EXTENSIONS = %w(module.css).freeze

    def __ls_css_module_sidecar_file
      @__ls_css_module_sidecar_files ||= sidecar_files(CSS_MODULE_SIDECAR_EXTENSIONS).first
    end

    def __ls_style_class
      @__ls_style_class ||= Class.new do
        include Singleton
      end
    end

    def __ls_define_styles_if_necessary!
      return if @__ls_styles_defined

      if !__ls_css_module_sidecar_file || const_defined?(:Styles)
        @__ls_styles_defined = true
        return
      end

      mod = LiveStyle::CSSModule.parse(
        self.name.underscore.gsub("/", "_"), File.read(__ls_css_module_sidecar_file)
      )

      defs = mod.class_names.map do |class_name|
        "def #{class_name}; #{class_name.inspect}; end"
      end

      __ls_style_class.class_eval <<~RUBY, __FILE__, __LINE__ + 1
        #{defs.join("\n")}

        def [](key)
          if to_set.include?(key)
            key
          else
            raise KeyError, "\#{key.inspect} is not a valid class name"
          end
        end

        def to_a
          @list ||= #{mod.class_names.to_a.inspect}
        end

        def to_set
          @set ||= Set.new(to_a)
        end
      RUBY

      const_set(:Styles, __ls_style_class)

      @__ls_styles_defined = true
    end
  end

  module InstanceMethods
    def styles
      self.class.__ls_define_styles_if_necessary!
      self.class::Styles.instance
    end
  end

  module Overrides
    def render_in(view_context, &block)
      UseContext.use_context(:__ls_tracked_renders, :component_classes) do |component_classes|
        if component_classes
          component_classes << self.class
        end
      end

      super
    end
  end
end
