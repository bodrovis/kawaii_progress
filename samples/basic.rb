# frozen_string_literal: true

require_relative '../lib/kawaii_progress'

bar = KawaiiProgress::Bar.new('Processing', total: 60)

begin
  60.times do
    sleep 0.05
    bar.advance
  end
ensure
  bar.finish
end
