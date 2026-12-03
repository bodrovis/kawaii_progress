# frozen_string_literal: true

require 'spec_helper'

RSpec.describe KawaiiProgress::Snapshot do
  subject(:snapshot) do
    described_class.new(
      title: 'Processing',
      total: total,
      current: current,
      elapsed: elapsed,
      finished: finished
    )
  end

  let(:total) { 100 }
  let(:current) { 20 }
  let(:elapsed) { 5.0 }
  let(:finished) { false }

  it 'is immutable' do
    expect(snapshot).to be_frozen
  end

  describe '#progress' do
    it 'returns the completion ratio' do
      expect(snapshot.progress).to eq(0.2)
    end

    context 'when the total is zero' do
      let(:total) { 0 }
      let(:current) { 0 }

      it 'returns zero' do
        expect(snapshot.progress).to eq(0.0)
      end
    end
  end

  describe '#percentage' do
    it 'returns the completion percentage' do
      expect(snapshot.percentage).to eq(20)
    end

    context 'when the percentage is fractional' do
      let(:total) { 3 }
      let(:current) { 2 }

      it 'rounds the percentage' do
        expect(snapshot.percentage).to eq(67)
      end
    end
  end

  describe '#rate' do
    it 'returns the number of completed items per second' do
      expect(snapshot.rate).to eq(4.0)
    end

    context 'when elapsed time is an integer' do
      let(:current) { 5 }
      let(:elapsed) { 2 }

      it 'preserves fractional values' do
        expect(snapshot.rate).to eq(2.5)
      end
    end

    context 'when no time has elapsed' do
      let(:elapsed) { 0.0 }

      it 'returns zero' do
        expect(snapshot.rate).to eq(0.0)
      end
    end

    context 'when no progress has been made' do
      let(:current) { 0 }

      it 'returns zero' do
        expect(snapshot.rate).to eq(0.0)
      end
    end
  end

  describe '#eta' do
    it 'returns the estimated remaining time' do
      expect(snapshot.eta).to eq(20)
    end

    context 'when no progress has been made' do
      let(:current) { 0 }

      it 'returns nil' do
        expect(snapshot.eta).to be_nil
      end
    end

    context 'when no time has elapsed' do
      let(:elapsed) { 0.0 }

      it 'returns nil' do
        expect(snapshot.eta).to be_nil
      end
    end

    context 'when the total is reached' do
      let(:current) { 100 }

      it 'returns zero' do
        expect(snapshot.eta).to eq(0)
      end
    end
  end

  describe '#finished?' do
    it 'returns false for an unfinished task' do
      expect(snapshot).not_to be_finished
    end

    context 'when the task is finished' do
      let(:finished) { true }

      it 'returns true' do
        expect(snapshot).to be_finished
      end
    end
  end
end
