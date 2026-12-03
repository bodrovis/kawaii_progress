# frozen_string_literal: true

require 'forwardable'

module KawaiiProgress
  # Writes formatted progress lines to an output stream.
  # Interactive streams are updated in place, while non-interactive
  # streams receive only the final progress line.
  class Renderer
    extend Forwardable

    DEFAULT_WIDTH = Formatter::DEFAULT_WIDTH
    DEFAULT_FILLED = Formatter::DEFAULT_FILLED
    DEFAULT_EMPTY = Formatter::DEFAULT_EMPTY
    DEFAULT_FORMAT = Formatter::DEFAULT_FORMAT

    CLEAR_LINE = "\r\e[2K"

    attr_reader :output

    def_delegators :formatter, :width, :filled, :empty, :template

    def initialize(
      width: DEFAULT_WIDTH,
      output: $stderr,
      interactive: nil,
      filled: DEFAULT_FILLED,
      empty: DEFAULT_EMPTY,
      format: DEFAULT_FORMAT
    )
      @formatter = Formatter.new(
        width: width,
        filled: filled,
        empty: empty,
        format: format
      )

      @output = output
      @interactive = interactive.nil? ? detect_interactive? : interactive
    end

    def interactive?
      @interactive
    end

    def render(snapshot)
      return unless interactive?

      output.print("#{CLEAR_LINE}#{format_line(snapshot)}")
      output.flush
    end

    def finish(snapshot)
      prefix = interactive? ? CLEAR_LINE : ''

      output.puts("#{prefix}#{format_line(snapshot)}")
      output.flush
    end

    private

    attr_reader :formatter

    def detect_interactive?
      output.respond_to?(:tty?) && output.tty?
    end

    def format_line(snapshot)
      formatter.format(snapshot, columns: terminal_columns)
    end

    def terminal_columns
      return unless interactive? && width == :auto

      Terminal.columns(output)
    end
  end
end
