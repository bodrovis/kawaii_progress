# frozen_string_literal: true

require 'io/console'

module KawaiiProgress
  # Provides terminal dimension detection and approximate display width
  # calculations for formatted text.
  module Terminal
    class << self
      def columns(output)
        return unless output.respond_to?(:winsize)

        _, columns = output.winsize

        columns if columns.is_a?(Integer) && columns.positive?
      rescue IOError, SystemCallError, NotImplementedError
        nil
      end

      def display_width(text)
        # Strip ANSI styling sequences and count grapheme clusters.
        # Wide Unicode characters may occupy more than one terminal column,
        # so the resulting width is an approximation.
        text.gsub(/\e\[[0-9;:]*m/, '').each_grapheme_cluster.count
      end
    end
  end
end
