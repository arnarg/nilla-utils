{ config }:
let
  inherit (config) lib;

  reserved = [
    # npins + tack
    "__functor"
    # tack
    "_meta"
    "_patched"
    "_nested"
  ];

  isEvalFlake = pin: builtins.isAttrs pin && (pin._type or null) == "flake";

  # Evaluated flake pins (e.g. from tack) are loaded raw, except nixpkgs
  # which should go through nilla's nixpkgs loader to get per-system sets.
  isNixpkgs =
    pin:
    builtins.pathExists "${pin}/pkgs"
    && builtins.pathExists "${pin}/lib"
    && builtins.pathExists "${pin}/.version";
in
{
  options.generators.inputs = {
    pins = lib.options.create {
      type = lib.types.attrs.lazy lib.types.any;
      description = "Attribute set with input pins.";
      default.value = { };
    };
  };

  config = {
    inputs =
      builtins.mapAttrs
        (
          n: pin:
          if isEvalFlake pin && !(isNixpkgs pin) then
            {
              src = pin;
              loader = "raw";
            }
          else
            {
              src = pin;
            }
        )
        (
          lib.attrs.filter (n: pin: !(builtins.elem n reserved) && pin != null) config.generators.inputs.pins
        );
  };
}
