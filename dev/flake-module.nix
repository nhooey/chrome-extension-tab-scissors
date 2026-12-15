{
  inputs,
  self,
  ...
}:
{
  imports = [
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    let
      extension = self.packages.${system}.extension;
      tabScissors = self.packages.${system}.tab-scissors;
    in
    {
      # The repository's commands, as one tool: bin/tab-scissors.js, run
      # from the checkout so an edit takes effect without re-entering.
      devshells.default = {
        name = "chrome-extension-tab-scissors";
        packages = [ pkgs.nodejs ];
        commands = [
          {
            category = "dev";
            name = "tab-scissors";
            help = "The repository's commands: test, check, fmt, update (tab-scissors --help)";
            command = ''exec ${pkgs.nodejs}/bin/node "$PRJ_ROOT/bin/tab-scissors.js" "$@"'';
          }
        ];
      };

      checks = {
        inherit extension;
        tab-scissors = tabScissors;

        # `nix flake check` runs the Node tests in tests/unit/, through the tool.
        tests =
          pkgs.runCommand "tab-scissors-tests"
            {
              src = lib.fileset.toSource {
                root = ../.;
                fileset = lib.fileset.unions [
                  ../bin
                  ../public
                  ../src
                  ../tests
                ];
              };
              nativeBuildInputs = [ pkgs.nodejs ];
            }
            ''
              cd "$src"
              node bin/tab-scissors.js test
              touch "$out"
            '';
      };

      # `nix fmt` formats the tree, and `nix flake check` fails on an
      # unformatted file through treefmt-nix's `checks.treefmt`.
      treefmt = {
        projectRootFile = "flake.nix";
        programs.nixfmt.enable = true;
        programs.prettier.enable = true;
        settings.global.excludes = [
          ".agents/**" # installed third-party skills, not ours to reformat
          ".claude/**"
          "*.png"
        ];
      };
    };
}
