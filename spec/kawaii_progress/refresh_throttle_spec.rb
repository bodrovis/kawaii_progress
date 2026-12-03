# frozen_string_literal: true

require 'spec_helper'

RSpec.describe KawaiiProgress::RefreshThrottle do
  subject(:throttle) do
    described_class.new(interval: interval)
  end

  let(:interval) { 0.5 }

  describe '#initialize' do
    it 'uses the default refresh interval' do
      expect(described_class.new.interval).to eq(0.1)
    end

    it 'accepts a custom refresh interval' do
      expect(throttle.interval).to eq(0.5)
    end

    context 'when the interval is invalid' do
      [
        -0.1,
        nil,
        '0.5',
        Float::NAN,
        Float::INFINITY,
        -Float::INFINITY,
        Complex(1, 2)
      ].each do |invalid_interval|
        it "rejects #{invalid_interval.inspect}" do
          expect do
            described_class.new(interval: invalid_interval)
          end.to raise_error(
            ArgumentError,
            'Refresh interval must be a non-negative finite number'
          )
        end
      end
    end
  end

  describe '#due?' do
    it 'allows the initial render immediately' do
      expect(throttle.due?(100.0)).to be(true)
    end

    it 'does not modify the refresh state', :aggregate_failures do
      expect(throttle.due?(100.0)).to be(true)
      expect(throttle.due?(100.0)).to be(true)
    end

    context 'when reaching after-render' do
      before do
        throttle.mark_rendered(100.0)
      end

      it 'rejects an immediate subsequent render' do
        expect(throttle.due?(100.0)).to be(false)
      end

      it 'rejects a render before the interval has elapsed' do
        expect(throttle.due?(100.25)).to be(false)
      end

      it 'allows a render at the exact interval boundary' do
        expect(throttle.due?(100.5)).to be(true)
      end

      it 'allows a render after the interval has elapsed' do
        expect(throttle.due?(101.0)).to be(true)
      end
    end

    context 'when throttling is disabled' do
      let(:interval) { 0 }

      it 'allows renders without any elapsed time' do
        throttle.mark_rendered(100.0)

        expect(throttle.due?(100.0)).to be(true)
      end
    end
  end

  describe '#mark_rendered' do
    it 'measures the interval from the most recent render',
       :aggregate_failures do
      throttle.mark_rendered(100.0)
      throttle.mark_rendered(101.0)

      expect(throttle.due?(101.25)).to be(false)
      expect(throttle.due?(101.5)).to be(true)
    end
  end
end
