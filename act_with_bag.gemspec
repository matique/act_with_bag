lib = File.expand_path("../lib", __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "act_with_bag/version"

Gem::Specification.new do |s|
  s.name = "act_with_bag"
  s.version = ActWithBag::VERSION
  s.summary = "Flexible attributes for ActiveRecord models"
  s.description = "Add YAML-backed attributes to ActiveRecord models."
  s.authors = ["Dittmar Krall"]
  s.email = ["dittmar.krall@matiq.com"]
  s.homepage = "https://github.com/matique/act_with_bag"
  s.license = "MIT"

  s.platform = Gem::Platform::RUBY
  s.required_ruby_version = ">= 3"

  s.files = `git ls-files -z`.split("\x0")
  s.require_paths = ["lib"]

  s.add_dependency "activerecord", ">= 7.0"

  s.add_development_dependency "bundler"
  s.add_development_dependency "rake"
  s.add_development_dependency "combustion"
  s.add_development_dependency "minitest"
end
