# frozen_string_literal: true

require_relative '../lib/kawaii_progress'

# Simulate a task that fails after processing 12 out of 30 items.
begin
  KawaiiProgress.each(1..30, title: 'Importing records') do |record|
    sleep 0.08
    raise 'Simulated import failure' if record == 13
  end
rescue RuntimeError => e
  warn "Import stopped: #{e.message}"
end

# The wrapper also finalizes the bar when a block exits early.
result = KawaiiProgress.each(1..20, title: 'Searching') do |item|
  sleep 0.08
  break item if item == 8
end

puts "Found item #{result}; the bar counts only completed iterations."
