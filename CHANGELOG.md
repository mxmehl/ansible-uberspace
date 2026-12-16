# Changelog

## 0.1.0

- Initial release, consolidating the `uberspace-setup`, `uberspace-webdirs` and `uberspace-maintenance` roles of two separate repositories.
- New opt-in roles `backup` (borgmatic, including pushing the SSH key to the borg server) and `monitoring` (restricted Icinga check script).
- All variables are prefixed with `uberspace_`.
- Fix: consistent `changed_when` for mail domain removal. The unused `domain_del_arg` variable is gone.
- Fix: the borg key on a storagebox is restricted to the Uberspace user's directory instead of the inventory hostname.
