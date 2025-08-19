{
  description = "Nix package for git-remote-s3";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        
        git-remote-s3 = pkgs.python312Packages.buildPythonPackage rec {
          pname = "git-remote-s3";
          version = "0.2.5";
          
          src = pkgs.fetchFromGitHub {
            owner = "awslabs";
            repo = "git-remote-s3";
            rev = "d20d3ea63c4b2fc6fdc73c2813f5c9a95774112a";
            sha256 = "sha256-X+THr5N4WtI9TuoL/KMAKy1+r98knnVtJoE30N2Jh1U=";
          };
          
          pyproject = true;
          
          build-system = with pkgs.python312Packages; [
            poetry-core
          ];
          
          dependencies = with pkgs.python312Packages; [
            boto3
            botocore
          ];
          
          # Relax version constraints to work with nixpkgs versions
          pythonRelaxDeps = [
            "botocore"
            "boto3"
          ];
          
          nativeBuildInputs = with pkgs.python312Packages; [
            pythonRelaxDepsHook
          ];
          
          # The package should already install the scripts via poetry
          # No need for manual postInstall
          
          pythonImportsCheck = [ "git_remote_s3" ];
          
          meta = with pkgs.lib; {
            description = "Git remote helper for AWS S3";
            homepage = "https://github.com/awslabs/git-remote-s3";
            license = licenses.asl20;
            maintainers = [ ];
          };
        };
      in
      {
        packages = {
          default = git-remote-s3;
          git-remote-s3 = git-remote-s3;
        };
      });
}