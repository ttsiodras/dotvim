Remember to add this in your project's .clangd:

    Diagnostics:
      Suppress:
        - builtin_definition

...otherwise the addition of the GCC version of the system header files in the
compile_commands.json db (done via `post_process_compilation_database.py`) will
lead to *"re-definition of builtin"* errors that break the LSP from working.

restricted_net firewall (ufw)
-----------------------------
`rc.local.vim` used to create the `restricted_net` airgap with live `iptables`
commands - and it also ran `iptables -F INPUT`, which wiped ufw's jumps at every
boot (with `ufw enable` that left INPUT at policy DROP with no accepts, so even
loopback stopped working).

The firewall part now lives in ufw as a hook: `ufw/after.init` is the
restricted_net rule set, and `/etc/ufw/after.init` is a **symlink** to it, so ufw
runs it (with `start`/`stop`) on every enable/reload/disable. Single source of
truth - no copy in `/etc`, and `/etc/ufw/after.rules` keeps only what is not
ours (package defaults + the per-uid egress policy). `rc.local.vim` only creates
the docker network itself.
