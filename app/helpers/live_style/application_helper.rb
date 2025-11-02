# frozen_string_literal: true

module LiveStyle
  module ApplicationHelper
    def live_styles_tag
      @@live_styles_tag ||= content_tag("ls-css-module-assets", "")
    end
  end
end
