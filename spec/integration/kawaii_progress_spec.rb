# frozen_string_literal: true

require 'spec_helper'
require 'stringio'

RSpec.describe KawaiiProgress do
  it 'renders only the final state to a non-interactive output' do
    output = StringIO.new
    clock = object_double(KawaiiProgress::Clock, now: 100.0)

    bar = KawaiiProgress::Bar.new(
      'Processing',
      total: 10,
      width: 5,
      output: output,
      clock: clock
    )

    allow(clock).to receive(:now).and_return(105.0)

    10.times { bar.advance }
    bar.finish

    expect(output.string).to eq(
      "Processing [█████] 10/10 100% ETA 0s\n"
    )
  end

  it 'supports custom symbols and formatting' do
    output = StringIO.new

    bar = KawaiiProgress::Bar.new(
      'Processing',
      total: 10,
      width: 4,
      output: output,
      interactive: false,
      filled: '=',
      empty: '-',
      format: '%{title} [%{bar}] %{percentage}%%'
    )

    bar.advance(5)
    bar.finish

    expect(output.string).to eq(
      "Processing [==--] 50%\n"
    )
  end
end
