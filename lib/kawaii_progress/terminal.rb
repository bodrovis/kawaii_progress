# frozen_string_literal: true

require 'io/console'

module KawaiiProgress
  # Provides terminal dimension detection and approximate display width
  # calculations for formatted text.
  module Terminal
    ANSI_STYLING = /\e\[[0-9;:]*m/
    ZERO_WIDTH = /\A[\p{Mn}\p{Me}\p{Cf}\p{Default_Ignorable_Code_Point}]+\z/
    EMOJI = /\p{Emoji_Presentation}|\p{Emoji}\uFE0F|[0-9#*]\u20E3/

    class << self
      def columns(output)
        return unless output.respond_to?(:winsize)

        _, columns = output.winsize

        columns if columns.is_a?(Integer) && columns.positive?
      rescue IOError, SystemCallError, NotImplementedError
        nil
      end

      def display_width(text)
        plain = text.gsub(ANSI_STYLING, '')
        return plain.bytesize if plain.ascii_only?

        plain.each_grapheme_cluster.sum { |cluster| grapheme_width(cluster) }
      end

      private

      # Treat each combined emoji, including flags and ZWJ sequences, as two cells.
      def grapheme_width(cluster)
        return 0 if ZERO_WIDTH.match?(cluster)
        return 2 if EastAsianWidth::WIDE.match?(cluster) || EMOJI.match?(cluster)

        1
      end
    end
  end
end
