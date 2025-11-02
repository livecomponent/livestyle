# frozen_string_literal: true

module LiveStyle
  module AssetResolver
    class << self
      def resolve_sidecar_asset(absolute_sidecar_asset_path)
        relative_path = resolve_sidecar_asset_path(absolute_sidecar_asset_path)
        Rails.application.assets.resolver.resolve(relative_path)
      end

      private

      def resolve_sidecar_asset_path(sidecar_asset_path)
        asset_paths =
          Rails.application.config.paths.load_paths +
          Rails.application.config.paths.eager_load

        resolve_absolute_path(sidecar_asset_path, asset_paths)
      end

      def resolve_absolute_path(absolute_path, load_path)
        absolute_path = absolute_path.to_s

        load_path.each do |path|
          path = path.to_s
          path = "#{path}#{File::SEPARATOR}" unless path.end_with?(File::SEPARATOR)

          if absolute_path.start_with?(path)
            return absolute_path[path.size..]
          end
        end

        nil
      end
    end
  end
end
