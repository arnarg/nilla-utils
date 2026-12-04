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
          if isEvalFlake pin then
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
