# frozen_string_literal: true

require_relative '../lib/kawaii_progress'

# Without a block, .each returns an Enumerator.
results = KawaiiProgress.each(1..30, title: 'Calculating squares').map do |number|
  sleep 0.06
  number**2
end

puts "Calculated #{results.size} squares; the last result is #{results.last}."

# A lazy source whose size is unknown requires an explicit total.
source = Enumerator.new do |yielder|
  20.times { |index| yielder << "record-#{index + 1}" }
end

KawaiiProgress.each(source, title: 'Reading records', total: 20) do
  sleep 0.08
end
