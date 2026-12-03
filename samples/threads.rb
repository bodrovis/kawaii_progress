# frozen_string_literal: true

require_relative '../lib/kawaii_progress'

workers = 4
items_per_worker = 25
bar = KawaiiProgress::Bar.new(
  'Parallel workers',
  total: workers * items_per_worker,
  format: '%{title} [%{bar}] %{current}/%{total} | %{rate}/s | ETA %{eta}'
)

# All workers share one progress bar. Thread#value propagates worker errors.
threads = Array.new(workers) do |worker|
  Thread.new do
    items_per_worker.times do
      sleep(0.04 + (worker * 0.02))
      bar.advance
    end
  end
end

threads.each(&:value)
bar.finish

puts "Processed #{bar.current} items using #{workers} workers."
