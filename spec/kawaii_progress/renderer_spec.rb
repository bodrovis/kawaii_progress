# frozen_string_literal: true

require 'spec_helper'
require 'stringio'

RSpec.describe KawaiiProgress::Renderer do
  subject(:renderer) { described_class.new(output: output, **options) }

  let(:output) { StringIO.new }
  let(:options) { { width: 4, interactive: true } }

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
    it 'exposes the output and default formatting options' do
      expect(described_class.new(output: output)).to have_attributes(
        output: output,
        width: 30,
        filled: '█',
        empty: '░',
        template: KawaiiProgress::Formatter::DEFAULT_FORMAT
      )
    end
  end

  describe '#render' do
    it 'renders the current line without a newline' do
      renderer.render(snapshot)

      expect(output.string).to eq(
        "\r\e[2KProcessing [█░░░] 25/100 25% ETA 30s"
      )
    end

    it 'flushes the output' do
      allow(output).to receive(:flush)

      renderer.render(snapshot)

      expect(output).to have_received(:flush).once
    end

    it 'does not query terminal dimensions for a fixed width' do
      allow(KawaiiProgress::Terminal).to receive(:columns)

      renderer.render(snapshot)

      expect(KawaiiProgress::Terminal).not_to have_received(:columns)
    end
  end

  describe '#finish' do
    it 'renders the final state followed by a newline' do
      renderer.finish(snapshot.with(finished: true))

      expect(output.string).to eq(
        "\r\e[2KProcessing [█░░░] 25/100 25% ETA 30s\n"
      )
    end

    it 'flushes the output' do
      allow(output).to receive(:flush)

      renderer.finish(snapshot.with(finished: true))

      expect(output).to have_received(:flush).once
    end
  end

  describe '#interactive?' do
    context 'when interactive mode is explicitly enabled' do
      before do
        allow(output).to receive(:tty?).and_return(false)
      end

      it 'overrides a non-interactive output' do
        expect(renderer).to be_interactive
      end
    end

    context 'when interactive mode is explicitly disabled' do
      let(:options) { super().merge(interactive: false) }

      before do
        allow(output).to receive(:tty?).and_return(true)
      end

      it 'overrides an interactive output' do
        expect(renderer).not_to be_interactive
      end
    end

    context 'when interactive mode is detected automatically' do
      let(:options) { { width: 4 } }

      context 'when the output is a TTY' do
        before do
          allow(output).to receive(:tty?).and_return(true)
        end

        it 'enables interactive mode' do
          expect(renderer).to be_interactive
        end
      end

      context 'when the output is not a TTY' do
        it 'disables interactive mode' do
          expect(renderer).not_to be_interactive
        end
      end

      context 'when the output does not implement tty?' do
        let(:output) { Object.new }

        it 'disables interactive mode' do
          expect(renderer).not_to be_interactive
        end
      end
    end
  end

  context 'when interactive mode is disabled' do
    let(:options) { super().merge(interactive: false) }

    it 'does not write or flush intermediate states', :aggregate_failures do
      allow(output).to receive(:flush)

      renderer.render(snapshot)

      expect(output.string).to be_empty
      expect(output).not_to have_received(:flush)
    end

    it 'renders only the final line without ANSI escape sequences' do
      renderer.render(snapshot)
      renderer.finish(snapshot.with(finished: true))

      expect(output.string).to eq(
        "Processing [█░░░] 25/100 25% ETA 30s\n"
      )
    end

    it 'flushes the final output' do
      allow(output).to receive(:flush)

      renderer.finish(snapshot.with(finished: true))

      expect(output).to have_received(:flush).once
    end
  end

  context 'with custom formatting options' do
    let(:options) do
      super().merge(
        filled: '=',
        empty: '-',
        format: '%{title} [%{bar}]'
      )
    end

    it 'passes the formatting options to the formatter', :aggregate_failures do
      expect(renderer).to have_attributes(
        width: 4,
        filled: '=',
        empty: '-',
        template: '%{title} [%{bar}]'
      )

      renderer.finish(snapshot.with(finished: true))

      expect(output.string).to eq("\r\e[2KProcessing [=---]\n")
    end
  end

  context 'when automatic width is enabled' do
    let(:options) { super().merge(width: :auto) }

    it 'uses the current terminal width on every render' do
      allow(KawaiiProgress::Terminal)
        .to receive(:columns).with(output).and_return(41, 45)

      2.times { renderer.render(snapshot) }

      expect(output.string).to eq(
        "\r\e[2KProcessing [██░░░░░░] 25/100 25% ETA 30s" \
        "\r\e[2KProcessing [███░░░░░░░░░] 25/100 25% ETA 30s"
      )
    end

    context 'when interactive mode is disabled' do
      let(:options) { super().merge(interactive: false) }

      it 'uses the fallback width without querying the terminal',
         :aggregate_failures do
        allow(KawaiiProgress::Terminal).to receive(:columns)

        renderer.finish(snapshot.with(finished: true))

        expect(output.string).to include("[#{'█' * 8}#{'░' * 22}]")
        expect(KawaiiProgress::Terminal).not_to have_received(:columns)
      end
    end
  end

  context 'when formatting fails' do
    let(:options) { super().merge(format: '%{unknown}') }

    it 'does not modify the output during rendering', :aggregate_failures do
      expect { renderer.render(snapshot) }.to raise_error(KeyError)
      expect(output.string).to be_empty
    end

    it 'does not modify the output during final rendering', :aggregate_failures do
      expect { renderer.finish(snapshot.with(finished: true)) }.to raise_error(KeyError)
      expect(output.string).to be_empty
    end
  end
end
