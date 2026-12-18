# Changelog

## [0.3.0](https://github.com/mxmehl/ansible-uberspace/compare/v0.2.0...v0.3.0) (2026-12-18)


### 🚀 New Features

* add role for managing mail accounts (Uberspace 8 only) ([2860486](https://github.com/mxmehl/ansible-uberspace/commit/2860486d2b358b039c21aa21773855479848ae3a))

## [0.2.0](https://github.com/mxmehl/ansible-uberspace/compare/v0.1.0...v0.2.0) (2026-12-16)


### 🚀 New Features

* provide common roles used for setting up services ([f96288e](https://github.com/mxmehl/ansible-uberspace/commit/f96288eded2e75e3460a33aff5c98dcc0393979b))


### ⚙ Chores

* add release-please workflow ([8d516e2](https://github.com/mxmehl/ansible-uberspace/commit/8d516e25748e14c1347420cb57352deed39329e7))

## 0.1.0

- Initial release, consolidating the `uberspace-setup`, `uberspace-webdirs` and `uberspace-maintenance` roles of two separate repositories.
- New opt-in roles `backup` (borgmatic, including pushing the SSH key to the borg server) and `monitoring` (restricted Icinga check script).
- New building block roles for apps: `python_package` (uv install and migrations), `supervisord` (service ini, load and restart) and `web_backend` (web backend for a domain listed in `uberspace_web_domains`).
- All variables are prefixed with `uberspace_`.
- Fix: consistent `changed_when` for mail domain removal. The unused `domain_del_arg` variable is gone.
- Fix: the borg key on a storagebox is restricted to the Uberspace user's directory instead of the inventory hostname.
