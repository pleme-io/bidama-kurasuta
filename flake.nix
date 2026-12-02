{
  description = "bidama-kurasuta, a blue distribution";

  inputs.blue.url = "github:pleme-io/blue";
  inputs.engenho = {
    url = "github:pleme-io/engenho";
    flake = false;
  };

  outputs =
    { blue, engenho, ... }:
    let
      project = blue.lib.project { src = ./.; };
      fresh =
        builtins.readFile "${engenho}/engenho-types/blue/kinds.b"
        == builtins.readFile ./bidamas/kurasuta/kinds/kinds.b;
      kindsFresh =
        system:
        blue.inputs.nixpkgs.legacyPackages.${system}.runCommand "kurasuta-kinds-fresh" { } (
          if fresh then
            "touch $out"
          else
            ''
              echo "bidamas/kurasuta/kinds/kinds.b is not engenho-kube-codegen's output at the pinned engenho: copy engenho-types/blue/kinds.b from that revision over it" >&2
              exit 1
            ''
        );
    in
    project
    // {
      checks = builtins.mapAttrs (
        system: checks: checks // { kurasuta-kinds-fresh = kindsFresh system; }
      ) project.checks;
    };
}
