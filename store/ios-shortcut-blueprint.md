# iOS Shortcut Blueprint: Send Bank SMS to Wuduh

## What this Shortcut does

Apple does not allow Wuduh to read the iPhone SMS inbox directly. This Shortcut
acts as the bridge: it receives the bank message text from a personal Message
automation, URL-encodes it, and opens Wuduh with:

```text
wuduh://sms?body=[Encoded Message]
```

Wuduh then analyzes the message locally and shows the user a review screen.

Wuduh also supports quick action URLs for common screens:

```text
wuduh://action?name=scan_sms
wuduh://action?name=add_transaction
wuduh://action?name=ledger
wuduh://action?name=reports
```

On iOS, the app also declares Home Screen quick actions for:

- Add Transaction
- Scan Bank SMS
- Open Ledger

## Shortcut name

**Send Bank SMS to Wuduh**

## Import questions to add before sharing

When building the Shortcut on an iPhone, add import questions so the customer
can personalize it:

1. **Bank senders**
   - Example answer: `BankMuscat, NBO, BankDhofar`
   - Purpose: tells the user what senders to choose in the Message automation.
2. **Trigger words**
   - Example answer: `debited, credited, purchase, POS, salary, transfer`
   - Purpose: helps the user limit the automation to financial messages.
3. **Require confirmation**
   - Recommended default: `Yes`
   - Purpose: keeps users comfortable because bank messages are sensitive.

## Shortcut actions

Create these actions in the Shortcuts app:

1. **Receive Text**
   - Input: Shortcut Input
2. **If Shortcut Input has no value**
   - Action inside If: **Ask for Input**
   - Prompt: `Paste the bank SMS`
   - Input type: Text
3. **URL Encode**
   - Encode: the message text
4. **Text**
   - Value:

```text
wuduh://sms?body=[URL Encoded Text]
```

5. **Open URLs**
   - URL: the Text value above

## Personal automation setup for the user

The user does this once:

1. Open **Shortcuts** on iPhone.
2. Go to **Automation**.
3. Tap **+**.
4. Choose **Message**.
5. Set:
   - Sender: bank SMS sender names, or
   - Message Contains: words like `debited`, `credited`, `POS`, `salary`.
6. Add action: **Run Shortcut**.
7. Select **Send Bank SMS to Wuduh**.
8. Keep confirmation enabled if the user wants to review first.

## Publishing the one-tap link

The final public link must be created on the publisher's iPhone after the
Shortcut is built and reviewed:

1. Open the finished Shortcut.
2. Tap Share.
3. Choose **Copy iCloud Link**.
4. Paste the link into:
   - Wuduh Settings / iOS Shortcut help text.
   - App Store review notes.
   - Website or support page.

Do not publish a sample link. The production link must point to the exact
Shortcut tested with the signed iOS build.
