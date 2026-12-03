# frozen_string_literal: true

module KawaiiProgress
  # An immutable snapshot of a progress bar at a specific point in time.
  # All derived metrics are calculated from the same captured state
  # without accessing the clock or the original progress bar.
  Snapshot = Data.define(:title, :total, :current, :elapsed, :finished) do
    def finished?
      finished
    end

    def progress
      return 0.0 if total.zero?

      current.fdiv(total)
    end

    def percentage
      (progress * 100).round
    end

    def rate
      return 0.0 unless elapsed.positive?

      current.fdiv(elapsed)
    end

    def eta
      current_rate = rate
      return unless current_rate.positive?

      ((total - current) / current_rate).round
    end
  end
end
