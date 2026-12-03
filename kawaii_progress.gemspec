# frozen_string_literal: true

require_relative 'lib/kawaii_progress/version'

Gem::Specification.new do |spec|
  spec.name = 'kawaii_progress'
  spec.version = KawaiiProgress::VERSION
  spec.authors = ['Elijah S. Krukowski']
  spec.email = ['elskruk@proton.me']
  spec.summary = 'A lightweight, thread-safe progress bar for Ruby'

  spec.description = <<~DESCRIPTION
    KawaiiProgress provides customizable terminal progress bars with
    thread-safe updates, automatic refresh throttling, and ETA estimation.
    Built for modern Ruby with zero runtime dependencies and maximum kawaii.
  DESCRIPTION

  spec.homepage = 'https://github.com/bodrovis/kawaii_progress'
  spec.license = 'MIT'

  spec.required_ruby_version = '>= 3.4'

  spec.files = Dir[
    'lib/**/*',
    'LICENSE.md',
    'README.md'
  ]

  spec.require_paths = ['lib']

  spec.add_dependency 'zeitwerk', '~> 2.6'

  spec.metadata = {
    'rubygems_mfa_required' => 'true',
    'bug_tracker_uri' => "#{spec.homepage}/issues",
    'documentation_uri' => "#{spec.homepage}/blob/master/README.md",
    'changelog_uri' => "#{spec.homepage}/blob/master/CHANGELOG.md",
    'source_code_uri' => spec.homepage,
    'homepage_uri' => spec.homepage
  }
end
