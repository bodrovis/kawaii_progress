# frozen_string_literal: true

require 'zeitwerk'

loader = Zeitwerk::Loader.for_gem
loader.setup

# A lightweight, thread-safe progress bar for Ruby.
module KawaiiProgress
  class << self
    # Iterates over a collection while tracking its progress.
    # Returns an enumerator when called without a block.
    def each(enumerable, title: 'Processing', total: nil, **)
      return enum_for(__method__, enumerable, title: title, total: total, **) unless block_given?

      bar = Bar.new(title, total: resolve_total(enumerable, total), **)

      enumerable.each do |*items|
        yield(*items)
        bar.advance
      end
    ensure
      bar&.finish
    end

    private

    # An explicit total takes precedence over the collection size.
    # Not all enumerable objects provide a size method.
    # :reek:NilCheck
    # :reek:ManualDispatch
    def resolve_total(enumerable, total)
      return total unless total.nil?

      size = enumerable.size if enumerable.respond_to?(:size)

      return size if size.is_a?(Integer) && size >= 0

      raise ArgumentError, 'Cannot determine collection size; provide total explicitly'
    end
  end
end
