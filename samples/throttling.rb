# frozen_string_literal: true

require_relative '../lib/kawaii_progress'

bar = KawaiiProgress::Bar.new(
  'Fast updates',
  total: 100_000,
  refresh_interval: 0.25,
  format: '%{title} [%{bar}] %{percentage}%% | %{rate} items/s'
)

# Update the counter in bursts, but limit intermediate renders to 4/s.
begin
  100.times do
    1000.times { bar.advance }
    sleep 0.025
  end
ensure
  bar.finish
end

puts "Final counter: #{bar.current}/#{bar.total}"
