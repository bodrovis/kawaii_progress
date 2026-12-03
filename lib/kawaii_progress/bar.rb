# frozen_string_literal: true

require 'forwardable'

module KawaiiProgress
  # Tracks task progress, synchronizes state changes, and coordinates
  # rendering using immutable snapshots and configurable refresh intervals.
  class Bar
    extend Forwardable

    DEFAULT_REFRESH_INTERVAL = 0.1

    attr_reader :title, :total

    def_delegators :snapshot, :progress, :percentage, :elapsed, :rate, :eta

    def initialize(
      title,
      total:,
      enabled: true,
      clock: Clock,
      refresh_interval: DEFAULT_REFRESH_INTERVAL,
      renderer: nil,
      **render_options
    )
      validate_total!(total)

      @title = title.to_s.dup.freeze
      @total = total
      @enabled = enabled
      @clock = clock
      @throttle = RefreshThrottle.new(interval: refresh_interval)
      @renderer = resolve_renderer(renderer, render_options)

      @current = 0
      @started_at = clock.now
      @finished_at = nil
      @mutex = Mutex.new

      render(now: started_at)
    end

    def advance(step = 1)
      validate_step!(step)

      mutex.synchronize do
        return if finished_at

        previous = @current
        @current = [@current + step, total].min

        render(force: previous < total && @current == total)
      end
    end

    def finish
      mutex.synchronize do
        return if finished_at

        @finished_at = clock.now

        renderer.finish(build_snapshot(finished_at)) if renderable?
      end
    end

    def current
      mutex.synchronize { @current }
    end

    def enabled?
      @enabled
    end

    def finished?
      mutex.synchronize { !finished_at.nil? }
    end

    def snapshot
      mutex.synchronize do
        build_snapshot(finished_at || clock.now)
      end
    end

    private

    attr_reader :started_at, :finished_at, :mutex, :clock, :renderer, :throttle

    def resolve_renderer(renderer, options)
      return Renderer.new(**options) if renderer.nil?
      return renderer if options.empty?

      raise ArgumentError, 'Cannot combine a custom renderer with rendering options'
    end

    def renderable?
      enabled? && total.positive?
    end

    def render(force: false, now: nil)
      return unless renderable?

      now ||= clock.now

      return unless force || throttle.due?(now)

      renderer.render(build_snapshot(now))
      throttle.mark_rendered(now)
    end

    # Called under the mutex or during initialization, before the bar
    # is exposed to other threads.
    def build_snapshot(now)
      Snapshot.new(
        title: title,
        total: total,
        current: @current,
        elapsed: now - started_at,
        finished: !finished_at.nil?
      )
    end

    def validate_total!(total)
      return if total.is_a?(Integer) && total >= 0

      raise ArgumentError, 'Total must be a non-negative integer'
    end

    def validate_step!(step)
      return if step.is_a?(Integer) && step >= 0

      raise ArgumentError, 'Step must be a non-negative integer'
    end
  end
end
