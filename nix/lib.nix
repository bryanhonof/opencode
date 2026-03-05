{
  lib,
  writeText,
  opencode,
}:
{
  # Takes config (attrset, derivation, or path)
  # Returns wrapped opencode with OPENCODE_CONFIG pointing to config file
  withConfig =
    config:
    let
      configFile =
        if lib.isDerivation config || lib.isPath config then
          config
        else
          writeText "opencode-config.json" (builtins.toJSON config);
    in
    opencode.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        wrapProgram $out/bin/opencode \
          --set-default OPENCODE_CONFIG ${configFile}
      '';

      passthru = (old.passthru or { }) // {
        # Expose the config file for inspection/debugging
        configFile = configFile;
      };
    });

  # Alias for clarity when passing a file directly
  withConfigFile =
    configFile:
    opencode.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        wrapProgram $out/bin/opencode \
          --set-default OPENCODE_CONFIG ${configFile}
      '';

      passthru = (old.passthru or { }) // {
        inherit configFile;
      };
    });
}
