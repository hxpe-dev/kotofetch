{ pkgs ? import <nixpkgs> {} }:

pkgs.rustPlatform.buildRustPackage rec {
  pname = "kotofetch";
  version = "0.2.24";

  src = pkgs.fetchFromGitHub {
    owner = "hxpe-dev";
    repo = "kotofetch";
    rev = "v${version}";
    sha256 = "sha256-hPiNb4T0D1wJymgIvqqbFCmTnvy5V062e96bLTO0/qg=";
  };

  cargoHash = "sha256-D+xZD0xZnwFOCcTkw4T+ZKsYGwaQHzUkhNncrvPyytM=";

  meta = with pkgs.lib; {
    description = "Minimalist fetch tool for Japanese quotes (written in Rust)";
    homepage = "https://github.com/hxpe-dev/kotofetch";
    license = licenses.mit;
    platforms = platforms.unix;
  };
}