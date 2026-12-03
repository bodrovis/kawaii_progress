# Contributing to KawaiiProgress (˶ᵔ ᵕ ᵔ˶)

Thanks for stopping by! Whether you're fixing a bug, improving the documentation, or making our progress bars a little more kawaii, your contributions are welcome.

## Getting started

You'll need Ruby 3.3 or newer and Bundler.

Clone the repository and install the development dependencies:

```bash
git clone https://github.com/bodrovis/kawaii_progress.git
cd kawaii_progress
bundle install
```

You can try the gem locally without installing it from RubyGems:

```bash
bundle exec ruby samples/basic.rb
bundle exec ruby samples/custom_format.rb
bundle exec ruby samples/threads.rb
```

More examples are available in the [samples directory](../samples/).

## Running tests

We use [RSpec](https://rspec.info/) to test the gem:

```bash
bundle exec rspec
```

If you're adding a feature or fixing a bug, please include tests that cover the changed behavior. A few things to keep in mind:

- Use an injected clock for timing-related tests instead of `sleep`.
- Use `StringIO` to capture output without writing to an actual terminal.
- Prefer verifying doubles when mocking collaborators and real `Snapshot` objects when testing formatting.
- Keep unit tests focused on the responsibility of the component under test.

[SimpleCov](https://github.com/simplecov-ruby/simplecov) collects coverage data during the test run. You can find the report in `coverage/index.html`.

## Code quality

### RuboCop

Run [RuboCop](https://rubocop.org/) to check Ruby style and common coding mistakes:

```bash
bundle exec rubocop
```

To apply available automatic corrections, including unsafe ones:

```bash
bundle exec rubocop -A
```

Inspect the resulting diff before committing. Even a kawaii linter can get things wrong.

### Reek

Run [Reek](https://github.com/troessner/reek) to look for potential design problems:

```bash
bundle exec reek lib/
```

Treat its findings as suggestions rather than absolute rules. Don't introduce unnecessary abstractions just to silence a warning.

### Security checks

We use [bundler-audit](https://github.com/rubysec/bundler-audit) to check
our dependencies for known security vulnerabilities.

Before submitting a pull request, run:

```bash
bundle exec bundler-audit check --update
```

This updates the Ruby advisory database and checks the dependencies
listed in `Gemfile.lock` against known vulnerabilities.

If a vulnerability is detected, update the affected dependency whenever
possible and run the test suite again.

Even little kawaii gems deserve a little security love. ♡

## A few design principles

KawaiiProgress is meant to be a small library with a straightforward API. When making changes, please keep the following in mind:

- Keep progress tracking, formatting, and terminal output separate.
- Preserve thread-safe updates and consistent progress snapshots.
- Use monotonic time for timing calculations.
- Avoid unnecessary runtime dependencies and background threads.
- Keep non-interactive output free of terminal control sequences added by the renderer.
- Use UTF-8 and LF line endings, regardless of your operating system.

If a change affects the public API or introduces a new display option, please update the [README](../README.md) and add or update a sample where appropriate.

## Submitting a pull request

1. Fork the repository and create a branch for your change.
2. Implement the change and write or update the relevant tests.
3. Run RSpec, RuboCop, and Reek.
4. Commit your work with a descriptive message and open a pull request.

Explain the motivation behind the change and how you verified it. Keep unrelated fixes in separate pull requests whenever possible.

For substantial features or changes to the public API, opening an issue first is a good way to discuss the design before writing a lot of code.

## Reporting bugs

Found something that isn't quite as kawaii as it should be? Please open an issue with:

- A short explanation of what happened and what you expected instead.
- Your Ruby and KawaiiProgress versions.
- Your operating system and terminal, especially for display-related problems.
- A minimal Ruby example that reproduces the issue, along with any relevant output or error messages.

For rendering issues, it also helps to know whether the output is interactive or redirected to a file or CI log.

Remove credentials and other private information from anything you share.

## License

Contributions to KawaiiProgress are made under the [MIT License](../LICENSE.md).

Thanks for helping our little progress bars move forward! ♡
