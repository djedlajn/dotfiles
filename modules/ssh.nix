# SSH configuration with Bitwarden SSH Agent + traditional key fallback
#
# Priority:
# 1. Bitwarden SSH Agent (via SSH_AUTH_SOCK set in bitwarden.nix)
# 2. Keys in ~/.ssh/ (always available as fallback): the hybrid post-quantum
#    ML-DSA-44 + Ed25519 key first, then keys for hosts that reject it
# 3. macOS Keychain integration
#
# The system client (OpenSSH 10.5) cannot read ssh-mldsa44-ed25519 keys, so the
# nixpkgs client (10.6 or later) is installed and takes precedence on PATH.
{ pkgs, ... }: {
  programs.ssh = {
    enable = true;
    package = pkgs.openssh;
    enableDefaultConfig = false;

    settings = {
      # Default for all hosts (upstream ssh_config directive names)
      "*" = {
        # Tried in order when the Bitwarden agent has no accepted key; ssh
        # skips a file that does not exist. GitHub rejects
        # ssh-mldsa44-ed25519 keys (checked 2026-12-03), so RSA-4096 and
        # Ed25519 stay until every host accepts the hybrid key.
        IdentityFile = [
          "~/.ssh/id_mldsa44_ed25519"
          "~/.ssh/id_rsa4096"
          "~/.ssh/id_ed25519"
        ];
        AddKeysToAgent = "yes";
        ForwardAgent = true;
        # macOS Keychain integration; only Apple's /usr/bin/ssh knows this
        # option, so the nixpkgs client must be told to skip it.
        IgnoreUnknown = "UseKeychain";
        UseKeychain = true;
      };

      # OpenSSH on cc-remote's tailnet-only port, which accepts the hybrid
      # post-quantum key alone. Plain ssh agent@cc-remote stays Tailscale SSH.
      "cc-remote-pq" = {
        HostName = "cc-remote";
        Port = 2222;
        User = "agent";
        IdentityFile = "~/.ssh/id_mldsa44_ed25519";
        IdentitiesOnly = true;
        IdentityAgent = "none";
        HostKeyAlgorithms = "ssh-mldsa44-ed25519";
        KexAlgorithms = "mlkem768x25519-sha256";
        PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
      };

      # The same port on the LinkJar host; the tailnet policy in dev-remote
      # grants tcp:2222 on tag:linkjar.
      "linkjar-pq" = {
        HostName = "linkjar";
        Port = 2222;
        User = "operator";
        IdentityFile = "~/.ssh/id_mldsa44_ed25519";
        IdentitiesOnly = true;
        IdentityAgent = "none";
        HostKeyAlgorithms = "ssh-mldsa44-ed25519";
        KexAlgorithms = "mlkem768x25519-sha256";
        PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
      };

      # Bitbucket Cloud moved SSH to ssh.bitbucket.org; the old host refuses
      # connections. Both names publish the same host keys
      # (https://bitbucket.org/site/ssh), so the existing known_hosts entry
      # verifies both.
      "bitbucket.org" = {
        HostName = "ssh.bitbucket.org";
        HostKeyAlias = "bitbucket.org";
      };
      "ssh.bitbucket.org" = {
        HostKeyAlias = "bitbucket.org";
      };
    };
  };
}
