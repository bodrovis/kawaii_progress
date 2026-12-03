# frozen_string_literal: true

module KawaiiProgress
  # Provides monotonic timestamps for elapsed time calculations.
  # Can be replaced with a custom clock for deterministic testing.
  module Clock
    def self.now
      Process.clock_gettime(Process::CLOCK_MONOTONIC)
    end
  end
end
