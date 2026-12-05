# SecretSpec's Touch ID store: where project secrets live on this Mac.
#
# A project's secretspec.toml names its secrets and reads them through the
# user-level `touchid` provider alias this module registers:
#
#   touch.txt    Secure Enclave key that asks for a fingerprint. Each project
#                gets one sops file under ~/.local/share/secretspec/store,
#                encrypted to it.
#   session.txt  Secure Enclave key that never asks. A project encrypts its
#                session cache to it, so one fingerprint covers the cache's
#                lifetime (see a project's `cache = { ... max_age }`).
#
# Both keys are hybrid post-quantum and cannot leave this Mac. Neither store is
# a backup: Bitwarden holds the values, and a project's own sync refills the
# store (dev-remote: scripts/sync-secrets.sh).
#
# The keys are machine state, so activation creates what is missing and never
# replaces a key: a new key could not read the existing store.
{
  config,
  pkgs,
  lib,
  ...
}:
let
  configDir = "${config.home.homeDirectory}/.config/secretspec";
  keys = "${configDir}/keys";
  store = "${config.home.homeDirectory}/.local/share/secretspec/store";
  se = "${pkgs.age-plugin-se}/bin/age-plugin-se";
  # devenv ships the secretspec binary this profile uses.
  secretspec = "${pkgs.devenv}/bin/secretspec";
in
{
  # sops and SecretSpec's age provider run the plugin from PATH.
  home.packages = [ pkgs.age-plugin-se ];

  home.activation.secretspecTouchIdStore = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p ${keys} ${store}
    run chmod 700 ${keys} ${store}

    if [ ! -e ${keys}/touch.txt ]; then
      run ${se} keygen --pq --access-control any-biometry-or-passcode -o ${keys}/touch.txt
    fi
    if [ ! -e ${keys}/session.txt ]; then
      run ${se} keygen --pq --access-control none -o ${keys}/session.txt
    fi

    if [ -e ${keys}/touch.txt ] && [ -e ${keys}/session.txt ]; then
      run chmod 600 ${keys}/touch.txt ${keys}/session.txt

      # A project's manifest reads the session identity from this file, because
      # SecretSpec expands `~` in a dotenv path but not in an age identity path.
      if [ ! -e ${keys}/session.env ]; then
        run sh -c 'umask 077; printf "SESSION_IDENTITY=%s\n" "$(grep "^AGE-PLUGIN-SE-" ${keys}/session.txt)" > ${keys}/session.env'
      fi

      # sops would otherwise apply a project's own .sops.yaml to the store.
      if [ ! -e ${configDir}/sops.yaml ]; then
        run sh -c 'umask 077; printf "# Recipient of the Touch ID store: the Secure Enclave key in keys/touch.txt.\ncreation_rules:\n  - age: \"%s\"\n" "$(grep -o "age1tagpq1[a-z0-9]*" ${keys}/touch.txt | head -1)" > ${configDir}/sops.yaml'
      fi

      if ! ${secretspec} config global provider list 2>/dev/null | grep -q '^ *touchid = '; then
        run ${secretspec} config global provider add touchid \
          'sops://${store}/{project}.{profile}.enc.yaml?sops_config=${configDir}/sops.yaml&age_key_file=${keys}/touch.txt'
      fi
    fi
  '';
}
