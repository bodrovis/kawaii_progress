# frozen_string_literal: true

module KawaiiProgress
  # Controls rendering frequency using a configurable refresh interval.
  # Accepts externally supplied monotonic timestamps and does not
  # perform its own synchronization or clock access.
  class RefreshThrottle
    DEFAULT_INTERVAL = 0.1

    attr_reader :interval

    def initialize(interval: DEFAULT_INTERVAL)
      validate_interval!(interval)

      @interval = interval
      @last_rendered_at = nil
    end

    def due?(now)
      last_rendered_at.nil? ||
        now - last_rendered_at >= interval
    end

    def mark_rendered(now)
      @last_rendered_at = now
    end

    private

    attr_reader :last_rendered_at

    def validate_interval!(interval)
      return if interval.is_a?(Numeric) &&
                interval.real? &&
                interval.finite? &&
                interval >= 0

      raise ArgumentError, 'Refresh interval must be a non-negative finite number'
    end
  end
end
