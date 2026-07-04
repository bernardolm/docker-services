# atuin

Self-hosted [Atuin](https://atuin.sh) sync server for shell history synchronization across machines.

Uses SQLite for storage — no separate database container needed.

## Stack

| Service | Image                          | Purpose           |
|---------|--------------------------------|-------------------|
| atuin   | `ghcr.io/atuinsh/atuin:latest` | Atuin sync server |

## Setup

1. Copy `.env.sample` to `.env` and adjust the values:

```bash
cp .env.sample .env
```

2. Deploy using the shared Makefile:

```bash
make -f ../Makefile deploy
```

## Client configuration

After the server is running, configure each Atuin client to point to your server.

Edit `~/.config/atuin/config.toml`:

```toml
sync_address = "https://localhost:8888"
```

Or set the environment variable:

```bash
export ATUIN_SYNC_ADDRESS="https://localhost:8888"
```

Then register and sync:

```bash
atuin register -u <username> -e <email> -p <password>
atuin sync
```

## Ports

| Port | Service        |
|------|----------------|
| 8888 | Atuin HTTP API |

## Data storage

The SQLite database file is persisted at `$DOCKER_VOLUMES_ROOT_PATH/atuin/data/atuin.db` on the host via a bind-mounted volume. On NVMe storage this provides excellent performance for the shell history sync workload with zero configuration.

## Notes

- Set `ATUIN_OPEN_REGISTRATION=false` in `.env` after all users have registered.
- Use a reverse proxy (e.g. nginx, caddy) for TLS termination in production.
- The `server.toml` in `config/` is mounted read-only; environment variables from `.env` take precedence.
- Log rotation is configured at 3x10MB to prevent disk fill.
- `/tmp` inside the container is backed by tmpfs (RAM) to avoid unnecessary disk writes.

## References

- https://atuin.sh
- https://docs.atuin.sh/self-hosting/server-setup
- https://docs.atuin.sh/cli/self-hosting/docker
- https://github.com/atuinsh/atuin
