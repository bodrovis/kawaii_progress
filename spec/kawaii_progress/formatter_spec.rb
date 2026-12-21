# frozen_string_literal: true

require 'spec_helper'

RSpec.describe KawaiiProgress::Formatter do
  subject(:formatter) { described_class.new(**options) }

  let(:options) { { width: 4 } }

  let(:snapshot) do
    KawaiiProgress::Snapshot.new(
      title: 'Processing',
      total: 100,
      current: 25,
      elapsed: 10.0,
      finished: false
    )
  end

  describe '#initialize' do
    it 'uses the default formatting options' do
      expect(described_class.new).to have_attributes(
        width: 30,
        filled: '█',
        empty: '░',
        template: '%{title} [%{bar}] %{current}/%{total} %{percentage}%% ETA %{eta}'
      )
    end

    [0, -1, 2.5].each do |invalid_width|
      it "rejects a width of #{invalid_width.inspect}" do
        expect do
          described_class.new(width: invalid_width)
        end.to raise_error(ArgumentError, 'Width must be a positive integer or :auto')
      end
    end

    invalid_symbols = ['', nil]
    %i[filled empty].each do |option|
      invalid_symbols.each do |invalid_symbol|
        it "rejects #{option} set to #{invalid_symbol.inspect}" do
          expect do
            described_class.new(**{ option => invalid_symbol })
          end.to raise_error(
            ArgumentError, 'Progress bar symbols must be non-empty strings'
          )
        end
      end
    end

    ['', nil].each do |invalid_format|
      it "rejects a format of #{invalid_format.inspect}" do
        expect do
          described_class.new(format: invalid_format)
        end.to raise_error(ArgumentError, 'Format must be a non-empty string')
      end
    end
  end

  describe '#format' do
    it 'formats the default progress line' do
      expect(formatter.format(snapshot)).to eq(
        'Processing [█░░░] 25/100 25% ETA 30s'
      )
    end

    it 'formats an empty progress bar' do
      expect(formatter.format(snapshot.with(current: 0))).to eq(
        'Processing [░░░░] 0/100 0% ETA --'
      )
    end

    it 'formats a completed progress bar' do
      expect(formatter.format(snapshot.with(current: 100))).to eq(
        'Processing [████] 100/100 100% ETA 0s'
      )
    end

    it 'formats an unknown ETA when no time has elapsed' do
      expect(formatter.format(snapshot.with(elapsed: 0.0))).to end_with('ETA --')
    end

    context 'when the segment count requires rounding' do
      let(:options) { { width: 10 } }

      it 'rounds the number of completed segments' do
        expect(formatter.format(snapshot)).to include('[███░░░░░░░]')
      end
    end

    context 'with custom symbols' do
      let(:options) { super().merge(filled: '=', empty: '-') }

      it 'uses the specified symbols' do
        expect(formatter.format(snapshot)).to include('[=---]')
      end
    end

    context 'with Unicode symbols' do
      let(:options) { super().merge(filled: '♥', empty: '♡') }

      it 'uses the specified Unicode symbols' do
        expect(formatter.format(snapshot)).to include('[♥♡♡♡]')
      end
    end

    context 'with a custom template' do
      let(:options) do
        super().merge(
          format: '%{title}: %{percentage}%% | %{rate}/s | %{elapsed} elapsed'
        )
      end

      it 'formats the requested metrics' do
        expect(formatter.format(snapshot)).to eq(
          'Processing: 25% | 2.5/s | 10s elapsed'
        )
      end
    end

    context 'with an unknown placeholder' do
      let(:options) { super().merge(format: '%{unknown}') }

      it 'raises a key error' do
        expect { formatter.format(snapshot) }.to raise_error(KeyError)
      end
    end

    context 'when formatting durations' do
      let(:options) { { format: '%{eta} | %{elapsed}' } }

      {
        59 => '59s',
        60 => '1m 00s',
        125 => '2m 05s',
        3599 => '59m 59s',
        3600 => '1h 00m',
        7505 => '2h 05m'
      }.each do |seconds, expected|
        it "formats #{seconds} seconds as #{expected}" do
          # Half of the task is complete, so ETA equals elapsed time.
          state = snapshot.with(current: 50, elapsed: seconds.to_f)

          expect(formatter.format(state)).to eq("#{expected} | #{expected}")
        end
      end
    end

    context 'when a fixed width is configured' do
      it 'does not adjust the segment count to the terminal width' do
        expect(formatter.format(snapshot, columns: 1)).to include('[█░░░]')
      end
    end

    context 'when automatic width is enabled' do
      let(:options) { { width: :auto } }

      it 'fits the complete line within the available columns' do
        expect(formatter.format(snapshot, columns: 41)).to eq(
          'Processing [██░░░░░░] 25/100 25% ETA 30s'
        )
      end

      it 'falls back to the default width when columns are unavailable' do
        expect(formatter.format(snapshot)).to include(
          "[#{'█' * 8}#{'░' * 22}]"
        )
      end

      it 'renders an empty bar when the remaining text is too wide' do
        expect(formatter.format(snapshot, columns: 20)).to eq(
          'Processing [] 25/100 25% ETA 30s'
        )
      end

      it 'handles a one-column terminal' do
        expect(formatter.format(snapshot, columns: 1)).to include('Processing []')
      end

      context 'when the template contains multiple bars' do
        let(:options) { super().merge(format: '%{bar}|%{bar}') }

        it 'accounts for every occurrence of the bar' do
          expect(formatter.format(snapshot, columns: 12)).to eq('█░░░░|█░░░░')
        end
      end

      context 'with a wide title and mixed segment widths' do
        let(:options) { super().merge(filled: '😸', empty: '░', format: '%{title}[%{bar}]') }

        it 'fits the maximum number of segments while reserving one column' do
          expect(formatter.format(snapshot.with(title: '猫'), columns: 10)).to eq('猫[😸░░░]')
        end
      end

      context 'with multi-character segments' do
        let(:options) { super().merge(filled: '==', empty: '--', format: '%{bar}') }

        it 'accounts for the width of each segment' do
          expect(formatter.format(snapshot, columns: 10)).to eq('==------')
        end
      end
    end
  end
end
