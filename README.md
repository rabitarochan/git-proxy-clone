# git proxy-clone

Git subcommand for cloning repositories through an HTTP proxy.

## Usage

```
git proxy-clone [--proxy <host:port>] <remote_url> [<directory>]
```

### Options

- `--proxy`, `-x` `<host:port>` — Use the specified HTTP proxy for cloning
- `-h`, `--help` — Show help message

### Examples

Clone through a proxy:

```sh
git proxy-clone --proxy proxy.example.com:8080 https://github.com/user/repo.git
```

Clone bypassing global/system proxy settings (direct connection):

```sh
git proxy-clone https://github.com/user/repo.git
```

### Behavior

- **With `--proxy`**: Clones using the specified proxy and saves `remote.origin.proxy` to the cloned repository's git config.
- **Without `--proxy`**: Bypasses any global/system proxy settings and clones with a direct connection. No proxy config is saved.

## Install

### Unix / macOS

```sh
sudo ./install.sh
```

### Windows (PowerShell as Administrator)

```powershell
.\install.ps1
```

Both scripts copy `git-proxy-clone` to `git --exec-path`, making it available as `git proxy-clone`.

## Testing

```sh
bash tests/test-proxy-clone.sh
```

## License

MIT
