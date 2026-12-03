# frozen_string_literal: true

require 'simplecov'

SimpleCov.start do
  if ENV['CI']
    require 'simplecov-lcov'

    SimpleCov::Formatter::LcovFormatter.config do |c|
      c.report_with_single_file = true
      c.single_report_path = 'coverage/lcov.info'
    end

    formatter SimpleCov::Formatter::LcovFormatter
  end

  skip '/spec/'
end

require 'kawaii_progress'

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.mock_with(:rspec) do |mocks|
    mocks.verify_partial_doubles = true
  end
end
