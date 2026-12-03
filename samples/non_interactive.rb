# frozen_string_literal: true

require 'stringio'
require_relative '../lib/kawaii_progress'

# Force non-interactive output, even when running in a terminal.
puts 'Non-interactive mode (one final line):'
KawaiiProgress.each(1..20, title: 'Batch job', interactive: false, output: $stdout) do
  sleep 0.06
end

# Capture progress output in memory. TTY detection disables intermediate renders.
output = StringIO.new
KawaiiProgress.each(1..10, title: 'Captured job', output: output) do
  sleep 0.04
end
puts "Captured output: #{output.string.inspect}"

# Disabling rendering does not disable the progress counter.
bar = KawaiiProgress::Bar.new('Silent job', total: 10, enabled: false)
10.times { bar.advance }
bar.finish
puts "Silent job: #{bar.current}/#{bar.total}"
