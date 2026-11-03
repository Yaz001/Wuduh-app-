# API v1

All authenticated requests use `Authorization: Bearer <session-token>`. JSON errors are `{ "error": { "code": "...", "message": "Arabic explanation" } }`. Statuses: 401 session/login error, 404 absent or unowned resource, 409 overlap/history conflict, 422 invalid input, 429 auth attempt limit. A resource belonging to another owner is treated as not found.

| Method | Path (relative to /v1) | Purpose |
|---|---|---|
| POST | `/auth/register` | `{name,email,password}`; password 10–128 characters |
| POST | `/auth/login` | `{email,password}`; returns `{token,user}` |
| GET | `/auth/me` | Session owner |
| POST | `/auth/logout` | Revoke current session |
| DELETE | `/account` | `{password}`; delete owner's records and sessions |
| GET | `/sync` | User, Oman today, properties, bookings, expenses, price_rules, latest 100 notifications |
| POST | `/properties` | `{name,location,weekday_baisa,weekend_baisa}` |
| PATCH | `/properties/:id` | Edit fields; optional `photo_data` as base64 JPEG/PNG or null |
| DELETE | `/properties/:id` | Only properties without booking/expense history |
| POST | `/quote` | `{property_id,start,end}`; total and each night's rate |
| POST | `/bookings` | `{property_id,guest,phone?,start,end,amount_baisa?,notes?,kind?}` |
| PATCH | `/bookings/:id` | Edit fields or `{status:"cancelled"}`; cancelled bookings remain historical |
| POST | `/expenses` | `{property_id,name,category,amount_baisa,date}` |
| PATCH | `/expenses/:id` | Edit expense fields |
| DELETE | `/expenses/:id` | Remove an expense |
| POST | `/price-rules` | `{property_id,name,start,end,nightly_baisa}`; overlapping rules rejected |
| DELETE | `/price-rules/:id` | Remove seasonal rate; existing bookings unchanged |
| POST | `/notifications/read` | Mark this owner's notifications as read |
| GET | `/reports?month=YYYY-MM` | Owner-wide totals and per-property operating results |

Dates: ISO `YYYY-MM-DD`, arrival inclusive and checkout exclusive. Stay length 1–365 nights. `kind` is `booking` (default) or `maintenance`; maintenance creates a zero-value availability block. Quote seasonal rules override Friday/Saturday or weekday rates. A booking may use a manually entered total; price edits do not reprice existing bookings.

Amounts are non-negative integer baisa, up to 1,000,000,000 per entered amount. Categories: `العامل والتنظيف`, `الماء`, `الكهرباء`, `الإنترنت`, `الصيانة`, `مستلزمات`, `أخرى`.

Sessions expire after 30 days. Only hashes of tokens are stored. Passwords use salted scrypt. The database contains guest and property data: restrict filesystem access and include backups in retention/deletion policies. Property photos are capped at roughly 2 MB; requests are capped at 3 MB. Browser origins require explicit allowlisting. The auth rate limit is process-local; if you add multiple instances or proxy all traffic, configure an appropriate edge rate limit and client-IP policy.
