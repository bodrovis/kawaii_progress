# frozen_string_literal: true

module KawaiiProgress
  # Builds a formatted progress line using the current progress state,
  # customizable symbols, and an optional terminal width.
  # Does not perform any I/O operations.
  class Formatter
    DEFAULT_WIDTH = 30
    DEFAULT_FILLED = '█'
    DEFAULT_EMPTY = '░'
    DEFAULT_FORMAT = '%{title} [%{bar}] %{current}/%{total} %{percentage}%% ETA %{eta}'

    attr_reader :width, :filled, :empty, :template

    def initialize(
      width: DEFAULT_WIDTH,
      filled: DEFAULT_FILLED,
      empty: DEFAULT_EMPTY,
      format: DEFAULT_FORMAT
    )
      validate_width!(width)
      validate_symbol!(filled)
      validate_symbol!(empty)
      validate_format!(format)

      @width = width
      @filled = filled
      @empty = empty
      @template = format
    end

    def format(snapshot, columns: nil)
      values = format_values(snapshot)
      progress = snapshot.progress

      build_line = lambda do |segments|
        format_with_width(values, progress, segments)
      end

      build_line.call(resolve_width(columns, &build_line))
    end

    private

    def format_values(snapshot)
      {
        title: snapshot.title,
        current: snapshot.current,
        total: snapshot.total,
        percentage: snapshot.percentage,
        eta: format_duration(snapshot.eta),
        elapsed: format_duration(snapshot.elapsed.round),
        rate: Kernel.format('%.1f', snapshot.rate)
      }
    end

    def format_with_width(values, progress, segments)
      Kernel.format(
        template,
        **values, bar: progress_bar(progress, segments)
      )
    end

    def resolve_width(columns, &)
      return width unless width == :auto
      return DEFAULT_WIDTH unless columns.is_a?(Integer) && columns.positive?

      # Reserve one column to reduce the risk of terminal line wrapping.
      fit_width(columns - 1, &)
    end

    def fit_width(available)
      # Find the largest segment count that fits within the available
      # space, accounting for the entire formatted line.
      overflow = (0..available).bsearch do |segments|
        Terminal.display_width(yield(segments)) > available
      end

      overflow ? [overflow - 1, 0].max : available
    end

    def progress_bar(progress, segments)
      completed = (segments * progress).round
      remaining = segments - completed

      (filled * completed) + (empty * remaining)
    end

    def format_duration(seconds)
      return '--' if seconds.nil?
      return "#{seconds}s" if seconds < 60

      minutes, seconds = seconds.divmod(60)
      return "#{minutes}m #{seconds.to_s.rjust(2, '0')}s" if minutes < 60

      hours, minutes = minutes.divmod(60)

      "#{hours}h #{minutes.to_s.rjust(2, '0')}m"
    end

    def validate_width!(width)
      return if width == :auto
      return if width.is_a?(Integer) && width.positive?

      raise ArgumentError, 'Width must be a positive integer or :auto'
    end

    def validate_symbol!(symbol)
      return if symbol.is_a?(String) && !symbol.empty?

      raise ArgumentError, 'Progress bar symbols must be non-empty strings'
    end

    def validate_format!(format)
      return if format.is_a?(String) && !format.empty?

      raise ArgumentError, 'Format must be a non-empty string'
    end
  end
end
