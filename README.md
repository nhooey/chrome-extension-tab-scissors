# Tab Scissors

A Chrome extension that splits a window into two at the selected tab or glues windows' tabs back together from its toolbar button.

## Install

Build the unpacked extension with Nix:

```bash
nix build
```

Load the resulting `result/` directory as an unpacked extension at `chrome://extensions` with Developer mode enabled.

## Development

Enter the development shell and run the test suite or full flake checks:

```bash
nix develop
tab-scissors test
tab-scissors check
```

See [AGENTS.md](AGENTS.md) for the repository layout and conventions.

## License

MIT — see [LICENSE](LICENSE).
