# frozen_string_literal: true

module LiveStyle
  autoload :AssetResolver, "live_style/asset_resolver"
  autoload :AssetTracker,  "live_style/asset_tracker"
  autoload :Base,          "live_style/base"
  autoload :CSSModule,     "live_style/css_module"
end

if defined?(Rails)
  require "live_style/engine"
end
