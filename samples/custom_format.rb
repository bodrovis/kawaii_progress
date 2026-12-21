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

# An automatically sized bar with wide Unicode characters,
# emoji sequences, and ANSI styling.
KawaiiProgress.each(
  1..50,
  title: "\e[36m猫の餌やり\e[0m 🐾",
  width: :auto,
  filled: '😸',
  empty: '😿',
  format: '%{title} [%{bar}] %{percentage}%% | ETA %{eta}'
) do
  sleep 0.1
end

# Mix double-width emoji and single-width symbols.
# The number of segments adjusts as the bar fills up.
KawaiiProgress.each(
  1..50,
  title: '👨‍💻 Writing code',
  width: :auto,
  filled: '🚀',
  empty: '·',
  format: '%{title} [%{bar}] %{current}/%{total} | %{elapsed}'
) do
  sleep 0.1
end
