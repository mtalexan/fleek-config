{ lib, ... }: {
  options.custom.kitty.editor = lib.mkOption {
    type = lib.types.nullOr (lib.types.addCheck lib.types.singleLineStr (value: value != ""));
    default = null;
    description = "Editor command for Kitty and local file links. Null keeps Kitty's defaults.";
  };
}
