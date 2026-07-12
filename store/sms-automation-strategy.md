# Wuduh SMS Automation Strategy

## Product principle

The import experience should feel like: **add account once → enable the safe
handoff once → Wuduh files matching bank alerts locally**.

Wuduh must not ask for bank login credentials, full account numbers, full card
numbers, OTPs, or cloud sync. The only account identity needed is the bank name,
an optional nickname, and the last 4 visible digits from bank alerts.

## Account separation

Wuduh separates transactions with a stable local account key:

```text
bank identity + account/card kind + last 4 digits
```

Examples:

- Bank Muscat · Everyday · account ending 1500
- Bank Muscat · Savings · account ending 8842
- NBO · Visa card · card ending 7732

If two accounts are at the same bank, the masked digits keep them separate.
If a message does not contain digits, Wuduh asks the user to choose the account
before saving. The full account number is never required.

## iPhone strategy

Apple does not allow third-party apps to read the SMS inbox directly. The
store-safe approach is a personal Shortcuts automation:

1. User adds accounts in Wuduh with bank, nickname, and last 4 digits.
2. User installs a shared Shortcut named **Send Bank SMS to Wuduh**.
3. During Shortcut import, the Shortcut asks for:
   - bank sender names, for example `BankMuscat`, `NBO`, `BankDhofar`;
   - trigger words, for example `debited`, `credited`, `purchase`, `salary`;
   - whether to show confirmation before opening Wuduh.
4. User creates a personal **Message** automation in Shortcuts:
   - trigger: message from selected bank sender or message contains a bank word;
   - action: run **Send Bank SMS to Wuduh** with the message text.
5. Shortcut URL-encodes the message text and opens:

```text
wuduh://sms?body=[Encoded Message]
```

Wuduh receives the message through the URL scheme, detects amount, direction,
merchant, date, bank, and masked account digits, and can add the transaction
locally using the same parser as manual SMS analysis.

### Shortcut actions blueprint

The shared Shortcut should contain:

1. Receive text input from the Message automation.
2. If input is empty, ask for text.
3. URL Encode input.
4. Text action:

```text
wuduh://sms?body=[Encoded Text]
```

5. Open URLs.

Apple-hosted sharing is required for a one-tap public Shortcut link. Create the
Shortcut on an iPhone, add import questions for sender names/keywords, then use
Shortcuts → Share → Copy iCloud Link. Place that iCloud link in the app and
store listing once the publisher owns the final Shortcut.

## Android strategy

For Google Play, Wuduh avoids `READ_SMS`. Asking to scan the inbox creates
privacy anxiety and may trigger SMS-permission review.

The public Android automatic flow is:

1. User adds each bank account/card once in Wuduh.
2. User taps Settings → Automatic SMS setup.
3. Wuduh opens Android Notification Access.
4. User enables **Wuduh automatic import** once.
5. Bank SMS notifications with transaction wording are queued locally.
6. On the next app start, Wuduh imports queued alerts with the on-device parser.

Manual share/copy import remains available for users who do not want
Notification Access. This is safer than silent inbox scanning, requires no
SMS-inbox permission, and is easier to explain in the store privacy section.

## Optional enterprise/sideload variant

If a private organization wants automatic Android inbox import outside Google
Play, a separate build flavor can re-enable SMS permissions. That build should
be clearly labeled and distributed only where the publisher can satisfy local
policy and consent requirements.

## Customer wording

Use simple language:

> Wuduh does not connect to your bank. Add each account once using only the last
> 4 digits. On Android, you can enable Wuduh automatic import once so matching
> bank notifications are filed locally. On iPhone, add the Wuduh Shortcut and
> Message automation once. Wuduh reads the alert on your phone and never uploads
> it.
