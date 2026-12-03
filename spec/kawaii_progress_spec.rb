# frozen_string_literal: true

require 'spec_helper'
require 'stringio'

RSpec.describe KawaiiProgress do
  describe '.each' do
    let(:output) { StringIO.new }
    let(:collection) { [1, 2, 3] }

    let(:options) do
      {
        output: output,
        interactive: false,
        format: '%{title}: %{current}/%{total}'
      }
    end

    it 'yields every item in the collection' do
      items = []

      described_class.each(collection, **options) do |item|
        items << item
      end

      expect(items).to eq(collection)
    end

    it 'determines the total from the collection size' do
      described_class.each(collection, **options) { nil }

      expect(output.string).to eq("Processing: 3/3\n")
    end

    it 'accepts a custom title' do
      described_class.each(
        collection, title: 'Downloading', **options
      ) { nil }

      expect(output.string).to eq("Downloading: 3/3\n")
    end

    it 'returns the result of the underlying each method' do
      result = described_class.each(collection, **options) { nil }

      expect(result).to equal(collection)
    end

    it 'accepts an explicit total' do
      described_class.each(
        collection, total: 10, **options
      ) { nil }

      expect(output.string).to eq("Processing: 3/10\n")
    end

    it 'supports ranges' do
      described_class.each(1..5, **options) { nil }

      expect(output.string).to eq("Processing: 5/5\n")
    end

    it 'supports hashes' do
      items = {}

      described_class.each({ a: 1, b: 2 }, **options) do |key, value|
        items[key] = value
      end

      expect(items).to eq({ a: 1, b: 2 })
    end

    it 'supports empty collections' do
      described_class.each([], **options) { nil }

      expect(output.string).to be_empty
    end

    it 'supports disabled rendering' do
      described_class.each(
        collection, enabled: false, **options
      ) { nil }

      expect(output.string).to be_empty
    end

    context 'when the collection size is unknown' do
      let(:collection) do
        Enumerator.new do |yielder|
          3.times { |index| yielder << index }
        end
      end

      it 'requires an explicit total' do
        expect do
          described_class.each(collection, **options) { nil }
        end.to raise_error(
          ArgumentError,
          'Cannot determine collection size; provide total explicitly'
        )
      end

      it 'accepts an explicit total' do
        described_class.each(
          collection, total: 3, **options
        ) { nil }

        expect(output.string).to eq("Processing: 3/3\n")
      end
    end

    context 'when an exception occurs' do
      it 'propagates the exception' do
        expect do
          described_class.each(collection, **options) do |item|
            raise 'Something went wrong' if item == 2
          end
        end.to raise_error(RuntimeError, 'Something went wrong')
      end

      it 'renders the actual progress before propagating the exception' do
        expect do
          described_class.each(collection, **options) do |item|
            raise 'Something went wrong' if item == 2
          end
        end.to raise_error(RuntimeError, 'Something went wrong')

        expect(output.string).to eq("Processing: 1/3\n")
      end
    end

    context 'when iteration is interrupted' do
      it 'finalizes the progress bar', :aggregate_failures do
        result = described_class.each(collection, **options) do |item|
          break :stopped if item == 2
        end

        expect(result).to eq(:stopped)
        expect(output.string).to eq("Processing: 1/3\n")
      end
    end

    context 'when no block is given' do
      it 'returns an enumerator' do
        result = described_class.each(collection, **options)

        expect(result).to be_a(Enumerator)
      end

      it 'does not render until iteration begins' do
        described_class.each(collection, **options)

        expect(output.string).to be_empty
      end

      it 'supports enumerable methods', :aggregate_failures do
        result = described_class.each(collection, **options).map do |item|
          item * 2
        end

        expect(result).to eq([2, 4, 6])
        expect(output.string).to eq("Processing: 3/3\n")
      end
    end
  end
end
