{
  outputs =
    { self, ... }:
    let
      inputs = (import ./.tack) { } // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [
        (inputs.import-tree ./flake)
        (inputs.import-tree ./hosts)
        (inputs.import-tree ./modules)
      ];
    };
}
