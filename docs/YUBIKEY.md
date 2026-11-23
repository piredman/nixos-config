# YubiKey on terra and luna

The `security` module groups install `ykman`, Yubico Authenticator,
`fido2-token`, and `pamu2fcfg`. NixOS enables PC/SC for smartcard-capable
keys and uses systemd's built-in FIDO HID rules. No key is enrolled for
system authentication by default.

## Check the key

After a manual test rebuild, replug the key and run these from your local
desktop as your normal user:

```sh
fido2-token -L
ykman info
```

To test an OpenPGP-capable key, run `gpgconf --kill scdaemon` to reload its
configuration, then `gpg --card-status`. PC/SC access follows your active
desktop session. If `ykman` or GPG can't find the key, check
`journalctl -b -u pcscd` and `journalctl --user -u gpg-agent`.

Home Manager manages `~/.gnupg/scdaemon.conf` only. Merge any settings you
already had in that file before applying.

## Optional: use the key for sudo and polkit

1. Set a FIDO2 PIN if you don't already have one. Plug in only the primary key
   and enroll as your normal user:

   ```sh
   pamu2fcfg -N -o pam://yubikey -i pam://yubikey
   ```

   Swap in the backup key and run the same command with `-n`. Append its
   output (starting with `:`) to the **same line**.
2. Put the combined line in the chosen host's `settings.nix`. For `terra`:

   ```nix
   yubikey.pam = {
     enable = true;
     mappings = [ "redman:<primary credential>:<backup credential>" ];
   };
   ```

   Only explicitly opted-in hosts accept these credentials. The mapping
   contains public keys and credential handles; it is readable in the Nix
   store. Never put the PIN or private keys in Nix.
3. Keep a separate root shell open while testing manually with
   `sudo nixos-rebuild test --flake .#terra`. Use `sudo -k` before each
   `sudo -v` test so cached credentials don't mask failures. Check both keys,
   then unplug the key and verify the password fallback. Test a fresh polkit
   prompt separately before making the change permanent.

The PIN and touch can replace the account password for these prompts; this
does not require both the password and the key. Login, SSH authentication,
the lock screen, and LUKS are unchanged.
