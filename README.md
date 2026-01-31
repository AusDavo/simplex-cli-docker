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
cp .env.example .env
# Edit .env if you want to use your own SMP relay
docker compose up -d
```

## Configuration

Copy `.env.example` to `.env` and configure:

```bash
# Bot display name
SIMPLEX_USER=SimplexBot

# Your SMP relay (optional - uses public servers if not set)
SMP_SERVER=smp://YOUR_FINGERPRINT@your-relay.example.com
```

To join an external Docker network, create `docker-compose.override.yml`:

```yaml
services:
  simplex-cli:
    networks:
      - your-network

networks:
  your-network:
    external: true
```

## Connect Your Phone

1. Enter the CLI:
   ```bash
   docker exec -it simplex-cli simplex-chat
   ```

2. If using your own relay, set it:
   ```
   /smp smp://YOUR_FINGERPRINT@your-relay.example.com
   ```

3. Generate a contact address:
   ```
   /address
   ```

4. Scan the link as a QR code or paste into SimpleX app

5. Accept the connection:
   ```
   /ac 'Contact Name'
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

## Technical Notes

### Why socat?

SimpleX CLI binds its WebSocket server to `127.0.0.1` only, with no option to specify a bind address. The entrypoint uses socat to forward `0.0.0.0:5225` → `127.0.0.1:5226`, making the API accessible from other containers.

### Why expect?

The CLI requires interactive input to create the initial user profile. The `init-user.exp` script handles this automatically on first run.

## License

MIT
