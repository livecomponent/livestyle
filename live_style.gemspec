$:.unshift File.join(File.dirname(__FILE__), "lib")
require "live_style/version"

Gem::Specification.new do |s|
  s.name     = "live_style"
  s.version  = ::LiveStyle::VERSION
  s.authors  = ["Cameron Dutro"]
  s.email    = ["camertron@gmail.com"]
  s.homepage = "http://github.com/camertron/live_style"
  s.description = s.summary = "CSS module-like styling for ViewComponent."
  s.platform = Gem::Platform::RUBY

  s.add_dependency "railties", "~> 8.0"
  s.add_dependency "view_component", "~> 4.0"
  s.add_dependency "use_context", "~> 1.2"
  s.add_dependency "parse-css", "~> 1.0"

  s.require_path = "lib"

  s.files = Dir["{app,lib,spec,vendor}/**/*", "Gemfile", "LICENSE", "CHANGELOG.md", "README.md", "Rakefile", "live_style.gemspec"]
end
