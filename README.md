# SimpleX CLI Docker

Run [SimpleX Chat CLI](https://github.com/simplex-chat/simplex-chat) in Docker with WebSocket API enabled for bot integrations and private notifications.

## Why?

Most notification bots use Telegram or Signal. SimpleX offers better privacy:

| Service | Message Content | Metadata | Infrastructure |
|---------|----------------|----------|----------------|
| Telegram | Visible to Telegram | Fully exposed | Telegram servers |
| Signal | E2E encrypted | Phone numbers exposed | Signal servers |
| SimpleX (public) | E2E encrypted | Minimal | SimpleX servers |
| **SimpleX (self-hosted)** | E2E encrypted | You control it | Your servers |

## Quick Start

```bash
git clone git@github.com:AusDavo/simplex-cli-docker.git
cd simplex-cli-docker
docker compose up -d
```

## Connect Your Phone

1. Enter the CLI:
   ```bash
   docker exec -it simplex-cli simplex-chat
   ```

2. Generate a contact address:
   ```
   /address
   ```

3. Scan the link as a QR code or paste into SimpleX app

4. Accept the connection:
   ```
   /ac 'Contact Name'
   ```

## Using Your Own SMP Relay

If you run a [self-hosted SMP server](https://simplex.chat/docs/server.html), configure the CLI to use it:

```bash
docker exec -it simplex-cli simplex-chat
```

```
/smp smp://YOUR_FINGERPRINT@your-relay.example.com
```

Then delete and recreate your address:
```
/da
/address
```

Or set it in `docker-compose.yml`:

```yaml
command: ["-p", "5226", "-s", "smp://YOUR_FINGERPRINT@your-relay.example.com"]
```

## WebSocket API

The CLI exposes a WebSocket API on port 5225 for programmatic access from other containers.

**Connect:** `ws://simplex-cli:5225`

**Send command:**
```json
{"corrId": "1", "cmd": "/contacts"}
```

**Send message:**
```json
{"corrId": "2", "cmd": "@'Contact Name' Hello from the bot!"}
```

**Response format:**
```json
{"corrId": "1", "resp": {...}}
```

**Async events (incoming messages):**
```json
{"corrId": null, "resp": {...}}
```

## Docker Network

By default, the container joins no external networks. To connect from other containers, add your network to `docker-compose.yml`:

```yaml
networks:
  - your-network

networks:
  your-network:
    external: true
```

## Configuration

| Environment Variable | Default | Description |
|---------------------|---------|-------------|
| `SIMPLEX_USER` | `SimplexBot` | Display name for the bot |

## Technical Notes

### Why socat?

SimpleX CLI binds its WebSocket server to `127.0.0.1` only, with no option to specify a bind address. The entrypoint uses socat to forward `0.0.0.0:5225` → `127.0.0.1:5226`, making the API accessible from other containers.

### Why expect?

The CLI requires interactive input to create the initial user profile. The `init-user.exp` script handles this automatically on first run.

## License

MIT
