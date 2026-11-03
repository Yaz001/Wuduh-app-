# Backend deployment

Run a single Node 24 process or the supplied Docker container on persistent storage. The mobile app speaks HTTPS JSON to `/v1`; it does not require any website hosting product. Point the app's `API_BASE_URL` at that service when building production artifacts.

Example Caddy reverse proxy after setting your actual DNS:

```caddy
api.your-domain.example {
    reverse_proxy 127.0.0.1:8080
}
```

No domain or server has been provisioned by this repository. Docker Compose is loopback-only by default. If testing a physical Android device on a LAN, `npm start` binds `0.0.0.0`; allow your test device to reach the server's port, then set its LAN URL in the debug app's connection settings.

SQLite uses foreign keys, WAL, `BEGIN IMMEDIATE` transactions for booking changes, and overlap triggers. Back up with `backend/scripts/backup.mjs`, not by copying only the live main database file while WAL writes are active. Monitor disk space and keep backups separately. Process-local rate limiting should be supplemented at your reverse proxy before public traffic.

Before store distribution, supply your legal privacy/support details, test photo permissions, secure-session restoration, calendar and sharing on native iOS/Android devices, and configure a signed release build. The current in-app notification implementation does not send APNs/FCM pushes.
