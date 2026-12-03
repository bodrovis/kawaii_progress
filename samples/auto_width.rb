# frozen_string_literal: true

require_relative '../lib/kawaii_progress'

# Resize the terminal while this sample is running.
# ASCII segments avoid ambiguous Unicode display widths.
KawaiiProgress.each(
  1..150,
  title: 'Resize the terminal',
  width: :auto,
  filled: '=',
  empty: '-',
  format: '%{title} [%{bar}] %{percentage}%% | ETA %{eta}'
) do
  sleep 0.08
end
