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

## HTTP API

Other containers send messages through a small HTTP wrapper on port 5226.
Every request to `/send` needs the token from `SIMPLEX_API_TOKEN` (set it in
`.env`); with no token configured, `/send` refuses everything.

**Send a message to a group:**
```
POST http://simplex-cli:5226/send
X-Api-Token: <SIMPLEX_API_TOKEN>
Content-Type: application/json

{"group": "Group Name", "message": "Hello from the bot!"}
```

Missing or wrong token: `401`. Health check: `GET /health`.

The CLI's own WebSocket API (port 5225) stays bound to `127.0.0.1` inside the
container. It accepts any chat command with no authentication, so it is not
exposed to other containers.

## Technical Notes

### Using a locally built simplex-chat

Put the binary at `local-bin/simplex-chat` and rebuild; the Dockerfile installs
it over the release binary. Without it, the release from the official install
script is used.

### Why expect?

The CLI requires interactive input to create the initial user profile. The `init-user.exp` script handles this automatically on first run.

## License

MIT
