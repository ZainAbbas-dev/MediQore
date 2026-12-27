# 0008. Sending the emergency SMS

- **Status:** Built this way by the team on 27 December 2026 (amendment A5). The supervisor's confirmation is open, because the Tools table of the approved scope names another package.
- **Date:** 2026-12-27
- **Scope:** M5 FE-2, FE-4, LI-4

## The finding

The scope names `another_telephony` for the SMS option. It tells the app that Android has answered, but not what the answer was: a message Android refused (no credit, no service, flight mode) arrives in the app as "sent". The alert would then show as delivered when nobody got it. M5 FE-4 and SRS FR5.8 need the opposite: an unconfirmed SMS is "not yet delivered".

## What is built

A small channel of our own in the Android app, `EmergencyChannel.kt` (`org.mediqore/emergency`), using Android's own `SmsManager`:

- **Sent** only when Android reports every part of the message as sent. **Delivered** on the network's delivery report. Anything else is **Failed**, and she can try again.
- A report that arrives while the app is locked is kept and saved at the next unlock.
- The same channel says whether the phone has a network for SMS and calls, and rings the alarm.

The rest is as the scope says: `flutter_phone_direct_caller` calls, `permission_handler` asks for the permissions, and without the SMS permission `url_launcher` opens the SMS app with the message ready. The message goes from the LHW's own SIM; there is no server SMS gateway (LI-4).

## The message

Patient ID, LHW, area, danger signs and a map link to the home (the phone's GPS when the home has none). Never her name: an SMS is not encrypted. It is written in the app's language. An Urdu message is longer and may be charged as several SMS.

## To check on a real phone

A sent, a delivered and a failed SMS, with one and with two SIMs. This cannot be tested without a phone.
