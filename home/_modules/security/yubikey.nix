{ lib, pkgs, ... }:

{
  home.packages = with pkgs; [
    yubikey-manager # CLI: ykman
    yubioath-flutter # GUI: Yubico Authenticator
    libfido2 # CLI: fido2-token
    pam_u2f # CLI: pamu2fcfg
  ];

  # Route just scdaemon through PC/SC. Leave gpg.conf, the keyring and the
  # existing system-managed gpg-agent alone.
  home.file.".gnupg/scdaemon.conf".text = ''
    disable-ccid
    pcsc-shared
  '';

  # On a fresh home, create the GnuPG directory privately before linking into it.
  home.activation.createYubiKeyGpgDir =
    lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
      ''
        run mkdir -p -m 700 "$HOME/.gnupg"
      '';
}
