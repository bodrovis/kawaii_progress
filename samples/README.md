# KawaiiProgress samples

Run these scripts from the repository root. They load the local library directly, so you do not need to install the gem. Use Ruby 3.3 or newer.

```sh
ruby samples/basic.rb
```

You can also use `bundle exec ruby samples/basic.rb` if you prefer running with your project's bundle.

| Script | Demonstrates |
| --- | --- |
| `basic.rb` | Manual progress updates and finalization |
| `custom_format.rb` | ASCII and Unicode bars, custom templates, variable delays |
| `auto_width.rb` | Automatic width; resize your terminal during the demo |
| `enumerable.rb` | Enumerator integration, `map`, and explicit totals for unsized sources |
| `threads.rb` | Concurrent updates to a single bar from four workers |
| `throttling.rb` | 100,000 updates with a 0.25-second refresh interval |
| `early_finish.rb` | Partial progress after an exception or `break` |
| `non_interactive.rb` | Final-only output, `StringIO` capture, and disabled rendering |

Run interactive demos in a real terminal. To see automatic non-interactive behavior, redirect standard error (the default progress output stream):

```sh
ruby samples/basic.rb 2> progress.log
```

All delays are simulated. The scripts do not download anything or modify application data.
