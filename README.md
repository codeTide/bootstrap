# codeTide bootstrap

This public repository contains reusable bootstrap helpers for installing
codeTide projects. The shared shell libraries provide terminal output,
environment validation, and secure GitHub repository access, while each project
directory provides a small installation entry point.

## Install BackhaulPlus

Run the BackhaulPlus bootstrap with:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/codeTide/bootstrap/main/backhaulplus/install.sh)
```

The bootstrap checks the host environment, accesses the BackhaulPlus repository,
clones it to `/opt/BackhaulPlus` (or updates an existing checkout), and runs
`/opt/BackhaulPlus/scripts/install.sh`.

Public repositories are accessed anonymously. A GitHub token is requested only
when anonymous access fails, is validated before use, and is kept only for the
duration of the bootstrap process.

### Configuration

The following environment variables may be set before running the bootstrap:

| Variable | Default | Description |
| --- | --- | --- |
| `BHP_REPOSITORY_URL` | `https://github.com/codeTide/BackhaulPlus.git` | Git repository to clone or update. |
| `BHP_CHECKOUT_DIR` | `/opt/BackhaulPlus` | Local checkout destination. |
| `BHP_INSTALL_SCRIPT` | `scripts/install.sh` | Installer path relative to the checkout directory. |

For example, to execute a custom installer within the checkout:

```bash
BHP_INSTALL_SCRIPT=custom/path/install.sh \
  bash <(curl -Ls https://raw.githubusercontent.com/codeTide/bootstrap/main/backhaulplus/install.sh)
```

The bootstrap must be run as root on Linux and requires Git.
