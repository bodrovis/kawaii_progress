# frozen_string_literal: true

require 'spec_helper'
require 'stringio'

RSpec.describe KawaiiProgress::Terminal do
  describe '.columns' do
    let(:output) { instance_double(IO, winsize: [24, 80]) }

    it 'returns the terminal width' do
      expect(described_class.columns(output)).to eq(80)
    end

    it 'returns nil when terminal dimensions are unavailable' do
      expect(described_class.columns(Object.new)).to be_nil
    end

    it 'returns nil when the terminal width is zero' do
      allow(output).to receive(:winsize).and_return([0, 0])

      expect(described_class.columns(output)).to be_nil
    end

    it 'handles IO errors' do
      allow(output).to receive(:winsize).and_raise(IOError)

      expect(described_class.columns(output)).to be_nil
    end

    it 'handles system call errors' do
      allow(output).to receive(:winsize).and_raise(Errno::ENOTTY)

      expect(described_class.columns(output)).to be_nil
    end
  end

  describe '.display_width' do
    it 'counts ASCII characters' do
      expect(described_class.display_width('Hello')).to eq(5)
    end

    it 'counts Unicode progress bar symbols' do
      expect(described_class.display_width('██░░')).to eq(4)
    end

    it 'ignores ANSI formatting sequences' do
      expect(
        described_class.display_width("\e[31mHello\e[0m")
      ).to eq(5)
    end

    it 'counts combining characters as a single grapheme' do
      expect(
        described_class.display_width("e\u0301")
      ).to eq(1)
    end

    {
      '100% #*' => 7,
      'Привет' => 6,
      '猫' => 2,
      '日本語' => 6,
      '한국어' => 6,
      'ＡＢＣ' => 6,
      'ｶ' => 1,
      'カ' => 2,
      '·' => 1,
      '😸😿' => 4,
      '👨‍💻' => 2,
      '👍🏻' => 2,
      '🇱🇻' => 2,
      '❤' => 1,
      '❤️' => 2,
      '1️⃣' => 2,
      "1\u20E3" => 2,
      "\u200B" => 0,
      "\u0301" => 0,
      "\e[31m猫\e[0m!" => 3
    }.each do |text, width|
      it "measures #{text.inspect} as #{width} columns" do
        expect(described_class.display_width(text)).to eq(width)
      end
    end

    it 'handles empty strings' do
      expect(described_class.display_width('')).to eq(0)
    end
  end
end
