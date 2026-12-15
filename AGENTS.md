# Tab Scissors

A Chrome extension (Manifest V2) that splits a window into two at the selected tab, or glues a window's tabs back together, by its toolbar button.

- `public/`: static browser assets (`manifest.json`, `options.html`, `icon10.png`, and `glueIcon.png`).
- `src/defaults.js`: the shipped defaults, every setting with its default and a comment.
  Code holds no defaults of its own.
- `src/config.js`: `loadConfig`, which merges the settings saved in `localStorage` over the defaults and refuses an unknown key or value, and `saveSetting`, which saves only what differs from the default.
  Loaded after `src/defaults.js`, as a background script and on the options page.
- `src/background/splitTabs.js`: the background script that moves the selected tab and those after it into a new window.
- `src/background/glueTabs.js`: the background script that moves other windows' tabs into the current one, and the toolbar button's handler, which runs the split or a glue as the options page chose.
- `src/tabLogic.js`: the pure functions behind both actions (where the split falls, the window geometry, which windows a glue gathers, and the toolbar button for each action), loaded as a background script, on the options page and by the tests under Node.
- `public/options.html` and `src/options/options.js`: the options page, choosing what the toolbar button does, saved to `localStorage` through `saveSetting`.
- `tests/unit/`: `node:test` suites.
  `config.test.js` checks the defaults file is complete and commented and tests the merge; `tabLogic.test.js` tests the pure functions; `background.test.js` loads the background scripts in the manifest's order against a recording fake `chrome` and clicks the toolbar button; `cli.test.js` tests `tab-scissors`.
- `bin/tab-scissors.js`: the repository's commands as one tool (see below).
- `nix/packages/default.nix`: exported Nix packages (`extension`, `tab-scissors`, and `default`).
- `dev/`: `flake-parts` development partition isolating contributor devShells, checks, and formatting inputs.

## Build and test

Build the unpacked extension with `nix build` (`packages.default` / `packages.extension`), which assembles `public/` and `src/` into `result/`.
The dev shell (`nix develop`) puts the repository's commands on its `PATH` as one tool, `tab-scissors`, and `menu` lists it:

- `tab-scissors test [<suite>...]`: the `node:test` suites in `tests/unit/`, all or the named ones (`tab-scissors test config`).
- `tab-scissors check`: `nix flake check`, the tests, package builds, and the formatting check.
- `tab-scissors fmt`: formats the tree with treefmt (nixfmt and prettier).
- `tab-scissors update`: updates the flake's inputs.

`tab-scissors --help` and `tab-scissors <command> --help` give the options.
The tool lives in `bin/tab-scissors.js`, and `tests/unit/cli.test.js` tests its argument parsing.
Project AI skills are declared in `.agents/skills.yaml` (`browser-extensions-and-game-mods`).

To try the extension, run `nix build` and load `result/` as an unpacked extension at `chrome://extensions` with Developer mode on.
