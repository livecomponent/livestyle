require "live_style"

module LiveStyle
  class Engine < ::Rails::Engine
    isolate_namespace LiveStyle

    initializer "live-style.include_helpers" do
      ActiveSupport.on_load(:action_controller) do
        helper LiveStyle::ApplicationHelper
      end
    end

    # @TODO: This doesn't quite work, i.e. you have to refresh twice to make changes
    # show up in the browser
    initializer "live-style.assets" do
      ActiveSupport.on_load(:action_controller) do
        include LiveStyle::AssetTracker
      end

      asset_dir = Rails.root.join("tmp", "live_style", "assets")
      FileUtils.mkdir_p(asset_dir)
      Rails.application.config.assets.paths << asset_dir

      Rails.application.config.to_prepare do
        FileUtils.rm_r(asset_dir) if File.exist?(asset_dir)
        FileUtils.mkdir_p(asset_dir)

        asset_paths =
          Rails.application.config.paths.load_paths +
          Rails.application.config.paths.eager_load

        asset_paths.each do |asset_path|
          Dir.chdir(asset_path) do
            Dir.glob(File.join("**", "*.module.css")) do |path|
              base_path = File.dirname(path)
              FileUtils.mkdir_p(File.join(asset_dir, base_path))
              FileUtils.cp(path, asset_dir.join(base_path))
            end
          end
        end
      end
    end
  end
end
