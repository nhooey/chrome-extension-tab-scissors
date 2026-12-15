{ pkgs }:
let
  inherit (pkgs) lib;
  manifest = lib.importJSON ../../public/manifest.json;

  extension = pkgs.stdenvNoCC.mkDerivation {
    pname = "chrome-extension-tab-scissors";
    inherit (manifest) version;
    src = lib.fileset.toSource {
      root = ../..;
      fileset = lib.fileset.unions [
        ../../public
        ../../src
      ];
    };
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -r public/. "$out/"
      cp -r src "$out/src"
      runHook postInstall
    '';
    meta = {
      description = "Chrome extension that splits a window into two at the selected tab or glues windows back together";
      license = lib.licenses.mit;
    };
  };

  tab-scissors = pkgs.stdenvNoCC.mkDerivation {
    pname = "tab-scissors";
    inherit (manifest) version;
    src = lib.fileset.toSource {
      root = ../..;
      fileset = ../../bin/tab-scissors.js;
    };
    buildInputs = [ pkgs.nodejs ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/bin"
      install -m 755 bin/tab-scissors.js "$out/bin/tab-scissors"
      runHook postInstall
    '';
    meta = {
      description = "CLI for the Tab Scissors Chrome extension repository";
      license = lib.licenses.mit;
      mainProgram = "tab-scissors";
    };
  };
in
{
  default = extension;
  inherit extension tab-scissors;
}
