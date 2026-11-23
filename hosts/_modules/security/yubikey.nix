{
  lib,
  pkgs,
  systemSettings,
  ...
}:

let
  yubikey = systemSettings.yubikey or { };
  pam = yubikey.pam or { };
  pamEnabled = pam.enable or false;
  u2fMappings = pam.mappings or [ ];
in
{
  # Smartcard daemon for CCID applets (OpenPGP, PIV, OATH / Yubico Authenticator)
  services.pcscd.enable = true;

  # Legacy OTP/challenge-response access; systemd already handles FIDO HID.
  services.udev.packages = [ pkgs.yubikey-personalization ];

  assertions = [
    {
      assertion = !pamEnabled || u2fMappings != [ ];
      message = "YubiKey PAM on ${systemSettings.hostname} requires an enrollment in yubikey.pam.mappings.";
    }
  ];

  # Keep password fallback and scope the key to sudo and polkit. Store the
  # public mapping somewhere the user can't rewrite. See docs/YUBIKEY.md.
  security.pam = lib.mkIf pamEnabled {
    u2f = {
      control = "sufficient";
      settings = {
        cue = true;
        pinverification = 1;
        userpresence = 1;
        origin = "pam://yubikey";
        appid = "pam://yubikey";
        authfile = pkgs.writeText "u2f-mappings" (lib.concatStringsSep "\n" u2fMappings + "\n");
      };
    };

    services = {
      sudo.u2f.enable = true;
      polkit-1.u2f.enable = true;
    };
  };
}
