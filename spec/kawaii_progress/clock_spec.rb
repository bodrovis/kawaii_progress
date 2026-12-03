# frozen_string_literal: true

require 'spec_helper'

RSpec.describe KawaiiProgress::Clock do
  describe '.now' do
    it 'returns a monotonic timestamp' do
      before = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      timestamp = described_class.now
      after = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      expect(timestamp).to be_between(before, after).inclusive
    end

    it 'returns the timestamp as a float' do
      expect(described_class.now).to be_a(Float)
    end
  end
end
