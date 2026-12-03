# frozen_string_literal: true

require_relative '../lib/kawaii_progress'

# A compact ASCII bar with speed and elapsed time.
KawaiiProgress.each(
  1..40,
  title: 'Downloading',
  width: 20,
  filled: '=',
  empty: '-',
  format: '%{title} [%{bar}] %{percentage}%% | %{rate} items/s | %{elapsed} elapsed'
) do |item|
  sleep((item % 5).zero? ? 0.15 : 0.04)
end

# A more kawaii bar with a different template.
KawaiiProgress.each(
  1..30,
  title: 'Feeding cats',
  width: 15,
  filled: '♥',
  empty: '♡',
  format: '%{title} %{bar} %{current}/%{total} | ETA %{eta}'
) do
  sleep 0.08
end
