# frozen_string_literal: true

require "use_context"

module LiveStyle
  module AssetTracker
    SUB_BANG = String.instance_method(:sub!)
    ASSET_TAG = "<ls-css-module-assets></ls-css-module-assets>".freeze

    def render(...)
      UseContext.provide_context(:__ls_tracked_renders, { component_classes: Set.new }) do
        super.tap do |result|
          UseContext.use_context(:__ls_tracked_renders, :component_classes) do |component_classes|
            asset_urls = component_classes.filter_map do |component_class|
              next unless component_class < LiveStyle::Base

              if (sidecar_stylesheet_path = component_class.__ls_css_module_sidecar_file)
                AssetResolver.resolve_sidecar_asset(sidecar_stylesheet_path)
              end
            end

            tags = asset_urls.map do |url|
              view_context.content_tag("link", "", rel: "stylesheet", href: url)
            end

            SUB_BANG.bind_call(result, ASSET_TAG, tags.join("\n"))
          end
        end
      end
    end
  end
end
