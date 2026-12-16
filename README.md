# Ansible collection `mxmehl.uberspace`

Roles to manage [Uberspace](https://uberspace.de) accounts, both Uberspace 7 (CentOS) and Uberspace 8 (Arch Linux). The roles run on the account itself, i.e. `remote_user` must be the Uberspace user.

## Roles

| Role | Purpose |
|---|---|
| `mxmehl.uberspace.setup` | Reconciles web and mail domains (domains not listed are removed!), generates SSH keys, manages `authorized_keys`, enables logs |
| `mxmehl.uberspace.webdirs` | Creates web directories, symlinks and static files below the document root |
| `mxmehl.uberspace.maintenance` | On-demand helpers: public IPs (tag `ips`), borg repository stats (tag `borg-stats`) |
| `mxmehl.uberspace.backup` | Opt-in. Installs and configures borgmatic, authorizes the account's SSH key on the borg server, schedules the backup |
| `mxmehl.uberspace.monitoring` | Opt-in. Provides a restricted check script that can be used as SSH forced command, e.g. for Icinga |
| `mxmehl.uberspace.python_package` | Building block for app roles. Installs or upgrades a PyPI application with uv and runs its migrations |
| `mxmehl.uberspace.supervisord` | Building block for app roles. Writes a supervisord service ini, loads it and restarts the service on demand |
| `mxmehl.uberspace.web_backend` | Building block for app roles. Points a web domain listed in `uberspace_web_domains` to a local port |

The building block roles are meant to be called from your own app roles with `include_role` and `vars:`. They assume Uberspace 7 with supervisord and an installed `uv`.

All variables are documented in the `defaults/main.yml` of the respective role and are prefixed with `uberspace_`. `uberspace_user` is required by all roles.

## Usage

Add the collection as a git submodule, so that Ansible finds it in the `collections/` directory next to your playbook:

```shell
git submodule add https://github.com/mxmehl/ansible-uberspace.git collections/ansible_collections/mxmehl/uberspace
```

The collection depends on `community.crypto` and `ansible.posix`.

```yaml
- name: Set up Uberspace accounts
  hosts: uberspace
  remote_user: "{{ uberspace_user }}"
  environment:
    PATH: /home/{{ uberspace_user }}/.local/bin:{{ ansible_env.PATH }}
  tasks:
    - name: Setup Uberspace
      ansible.builtin.include_role:
        name: mxmehl.uberspace.setup
```

Application roles that register a web backend should treat `uberspace_web_domains` as the single source of truth for domains, because `setup` removes every domain that is not listed there.

## Limitations

- `ansible-playbook --check` does not give meaningful results, as the `uberspace ... list` commands are skipped. Verify changes by running against a host and expecting `changed=0` for a second run.
- The `storagebox` backup destination type edits `authorized_keys` on the controller via `scp` and relies on the linear strategy so that all hosts of a play are handled in one go.

## License

Apache-2.0, see [LICENSE](LICENSE).
