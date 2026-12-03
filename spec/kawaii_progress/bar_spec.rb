# frozen_string_literal: true

require 'spec_helper'

RSpec.describe KawaiiProgress::Bar do
  subject(:bar) do
    described_class.new('Processing', clock: clock, renderer: renderer, **options)
  end

  let(:options) { { total: 100 } }
  let(:clock) { object_double(KawaiiProgress::Clock, now: 100.0) }
  let(:renderer) do
    instance_double(KawaiiProgress::Renderer, render: nil, finish: nil)
  end

  describe '#initialize' do
    it 'initializes the progress bar', :aggregate_failures do
      expect(bar.title).to eq('Processing')
      expect(bar.total).to eq(100)
      expect(bar.current).to eq(0)
      expect(bar).to be_enabled
      expect(bar).not_to be_finished
    end

    it 'renders the initial snapshot' do
      expected = KawaiiProgress::Snapshot.new(
        title: 'Processing', total: 100, current: 0, elapsed: 0.0, finished: false
      )

      bar

      expect(renderer).to have_received(:render).with(expected).once
    end

    it 'rejects rendering options when a custom renderer is provided' do
      expect do
        described_class.new('Processing', total: 100, renderer: renderer, width: 50)
      end.to raise_error(
        ArgumentError, 'Cannot combine a custom renderer with rendering options'
      )
    end

    it 'rejects unknown rendering options' do
      expect do
        described_class.new('Processing', total: 100, widht: 50)
      end.to raise_error(ArgumentError, /unknown keyword/)
    end

    [-1, 10.5, nil].each do |invalid_total|
      context "when the total is #{invalid_total.inspect}" do
        let(:options) { super().merge(total: invalid_total) }

        it 'raises an argument error' do
          expect { bar }.to raise_error(ArgumentError, 'Total must be a non-negative integer')
        end
      end
    end

    context 'when the refresh interval is invalid' do
      let(:options) { super().merge(refresh_interval: -0.1) }

      it 'raises an argument error' do
        expect { bar }.to raise_error(
          ArgumentError, 'Refresh interval must be a non-negative finite number'
        )
      end
    end
  end

  describe '#advance' do
    it 'increments the counter by one by default' do
      bar.advance

      expect(bar.current).to eq(1)
    end

    it 'increments the counter by the given step' do
      bar.advance(25)

      expect(bar.current).to eq(25)
    end

    it 'does not exceed the total' do
      bar.advance(150)

      expect(bar.current).to eq(100)
    end

    it 'accepts a zero step' do
      bar.advance(0)

      expect(bar.current).to eq(0)
    end

    [-1, 1.5, nil].each do |invalid_step|
      it "rejects a step of #{invalid_step.inspect}", :aggregate_failures do
        expect { bar.advance(invalid_step) }.to raise_error(
          ArgumentError, 'Step must be a non-negative integer'
        )
        expect(bar.current).to eq(0)
      end
    end

    it 'does not automatically finish the progress bar', :aggregate_failures do
      bar.advance(100)

      expect(bar).not_to be_finished
      expect(renderer).not_to have_received(:finish)
    end

    it 'ignores updates after finishing', :aggregate_failures do
      bar.advance(20)
      bar.finish
      bar.advance(30)

      expect(bar.current).to eq(20)
      expect(renderer).to have_received(:render).once
    end
  end

  describe 'progress metrics' do
    it 'exposes metrics from the current snapshot', :aggregate_failures do
      bar.advance(20)
      allow(clock).to receive(:now).and_return(105.0)

      expect(bar.progress).to eq(0.2)
      expect(bar.percentage).to eq(20)
      expect(bar.elapsed).to eq(5.0)
      expect(bar.rate).to eq(4.0)
      expect(bar.eta).to eq(20)
    end
  end

  describe '#finish' do
    it 'finalizes the actual progress regardless of the refresh interval', :aggregate_failures do
      bar.advance(20)
      allow(clock).to receive(:now).and_return(100.0625)
      bar.finish

      expect(bar).to be_finished
      expect(bar.current).to eq(20)
      expect(renderer).to have_received(:render).once
      expect(renderer).to have_received(:finish).with(
        have_attributes(current: 20, elapsed: 0.0625, finished: true)
      ).once
    end

    it 'preserves the final timing metrics without accessing the clock', :aggregate_failures do
      bar.advance(20)
      allow(clock).to receive(:now).and_return(105.0)
      bar.finish
      allow(clock).to receive(:now).and_raise('Unexpected clock access')

      expect(bar.elapsed).to eq(5.0)
      expect(bar.rate).to eq(4.0)
      expect(bar.eta).to eq(20)
    end

    it 'is idempotent', :aggregate_failures do
      bar.finish
      allow(clock).to receive(:now).and_raise('Unexpected clock access')
      2.times { bar.finish }

      expect(renderer).to have_received(:render).once
      expect(renderer).to have_received(:finish).once
    end

    it 'remains finished if final rendering fails', :aggregate_failures do
      bar
      allow(renderer).to receive(:finish).and_raise(IOError, 'Output failed')

      expect { bar.finish }.to raise_error(IOError, 'Output failed')
      expect(bar).to be_finished
      expect { bar.finish }.not_to raise_error
      expect(renderer).to have_received(:finish).once
    end
  end

  context 'when rendering is disabled' do
    let(:options) { super().merge(enabled: false) }

    it 'tracks and finalizes progress without rendering', :aggregate_failures do
      bar.advance(25)
      allow(clock).to receive(:now).and_return(105.0)
      bar.finish
      allow(clock).to receive(:now).and_raise('Unexpected clock access')

      expect(bar).not_to be_enabled
      expect(bar).to be_finished
      expect(bar.current).to eq(25)
      expect(bar.elapsed).to eq(5.0)
      expect(renderer).not_to have_received(:render)
      expect(renderer).not_to have_received(:finish)
    end
  end

  context 'when the total is zero' do
    let(:options) { super().merge(total: 0) }

    it 'keeps the counter at zero and finishes without rendering', :aggregate_failures do
      bar.advance
      bar.finish

      expect(bar.current).to eq(0)
      expect(bar.progress).to eq(0.0)
      expect(bar).to be_finished
      expect(renderer).not_to have_received(:render)
      expect(renderer).not_to have_received(:finish)
    end
  end

  context 'when updated concurrently' do
    let(:options) { super().merge(total: 10_000, enabled: false) }

    it 'does not lose increments' do
      progress_bar = bar

      threads = Array.new(10) do
        Thread.new do
          1000.times { progress_bar.advance }
        end
      end
      threads.each(&:value)

      expect(bar.current).to eq(10_000)
    end
  end

  describe 'render throttling' do
    let(:options) { super().merge(refresh_interval: 0.5) }

    it 'tracks progress between renders', :aggregate_failures do
      bar
      allow(clock).to receive(:now).and_return(100.25)
      bar.advance(25)

      expect(bar.current).to eq(25)
      expect(renderer).to have_received(:render).once
    end

    it 'renders the updated snapshot when the interval elapses', :aggregate_failures do
      bar
      allow(clock).to receive(:now).and_return(100.5)
      bar.advance(25)

      expect(renderer).to have_received(:render).with(bar.snapshot).once
      expect(renderer).to have_received(:render).twice
    end

    it 'measures the interval from the most recent render' do
      bar
      allow(clock).to receive(:now).and_return(101.0)
      bar.advance
      allow(clock).to receive(:now).and_return(101.25)
      bar.advance

      expect(renderer).to have_received(:render).twice
    end

    it 'forces a render only when reaching the total', :aggregate_failures do
      bar.advance(100)
      bar.advance

      expect(renderer).to have_received(:render).with(bar.snapshot).once
      expect(renderer).to have_received(:render).twice
    end

    context 'when the refresh interval is zero' do
      let(:options) { super().merge(refresh_interval: 0) }

      it 'renders every update' do
        5.times { bar.advance }

        expect(renderer).to have_received(:render).exactly(6).times
      end
    end
  end

  describe '#snapshot' do
    it 'captures the current state', :aggregate_failures do
      bar.advance(20)
      allow(clock).to receive(:now).and_return(105.0)

      state = bar.snapshot

      expect(state).to be_a(KawaiiProgress::Snapshot)
      expect(state).to have_attributes(
        title: 'Processing', total: 100, current: 20, elapsed: 5.0, finished: false
      )
    end

    it 'preserves captured progress and time after subsequent updates' do
      bar.advance(20)
      allow(clock).to receive(:now).and_return(105.0)
      state = bar.snapshot

      allow(clock).to receive(:now).and_return(150.0)
      bar.advance(30)
      bar.finish

      expect(state).to have_attributes(current: 20, elapsed: 5.0, finished: false)
    end

    it 'reads the clock once when capturing a snapshot', :aggregate_failures do
      bar
      allow(clock).to receive(:now).and_return(105.0)
      state = bar.snapshot

      expect(state).to have_attributes(progress: 0.0, percentage: 0, elapsed: 5.0, rate: 0.0, eta: nil)
      expect(clock).to have_received(:now).twice
    end

    it 'captures an immutable copy of the title', :aggregate_failures do
      title = +'Processing'
      progress_bar = described_class.new(title, total: 100, clock: clock, renderer: renderer)
      title.replace('Changed')

      expect(progress_bar.snapshot.title).to eq('Processing')
      expect(progress_bar.snapshot.title).to be_frozen
      expect(title).not_to be_frozen
    end
  end
end
