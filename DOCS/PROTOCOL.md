# Simple LFG Forever — `SLFGF1` Protocol Specification

This document describes the addon-to-addon communication protocol used by **Simple LFG Forever** (`SLFGF1`). It matches the **For Devs** tab inside the addon.

## Transport

- **Addon Message Prefix**: `SLFGF1` (registered via `C_ChatInfo.RegisterAddonMessagePrefix("SLFGF1")`)
- **Channels**:
  - **Mesh broadcast**: Hidden faction channel (`SLFGFNetA` / `SLFGFNetH` / `SLFGFNetN`, walking `2..5` if password-protected), `GUILD`, and `PARTY`/`RAID`.
  - **Direct messages**: `WHISPER` distribution for applications, acknowledgements, position updates, status replies, cancellations, and group offers.
- **Wire Format**: `TYPE~field1~field2~...`
- **Escaping**: `%` -> `%25`, `~` -> `%7E`, `|` -> `%7C`; line breaks are normalized to spaces.
- **Payload Limit**: 250 bytes (UTF-8 safe truncation).
- **Rate Limiting**: Token bucket (burst 4, ~2.85 msgs/sec) with automatic backoff on chat messaging lockdown (`11`) and throttle (`3` / `8`).

## Packet Types

| Type | Distribution | Fields (after `TYPE`) |
| --- | --- | --- |
| `P` | Mesh (`CHANNEL`/`GUILD`/`PARTY`/`RAID`) | `name`, `classFile`, `level`, `spec`, `primaryLang`, `extraLangs`, `continent`, `worldX`, `worldY`, `instanceMapID`, `activeFlag` (`1`/`0`), `mode` (`GROUP`/`SOLO`), `categoryID`, `activityIDs` (comma-separated), `roleCodes` (`T`/`H`/`D`), `groupSize`, `note`, `accountID`, `playstyle` |
| `APP` | `WHISPER` | `name`, `classFile`, `level`, `spec`, `roleCodes`, `primaryLang`, `extraLangs`, `continent`, `worldX`, `worldY`, `instanceMapID`, `activityID`, `note` |
| `ACK` | `WHISPER` | `recipientName` |
| `POS` | `WHISPER` | `continent`, `worldX`, `worldY`, `instanceMapID` |
| `CAN` | `WHISPER` | `applicantName` |
| `STS` | `WHISPER` | `status` (`INVITED` or `DECLINED`) |
| `OFR` | `WHISPER` | `leaderName`, `classFile`, `groupSize`, `activityID`, `language`, `note` |
| `DEL` | Mesh | `name` |
| `R` | Mesh | *(empty — requests fresh `P` presence from active listings)* |

## Security & Privacy Notes

- Addon messages are **not** encrypted or authenticated.
- Always validate and bound every incoming field, ignore malformed or unknown packet types, and never treat packet contents as trusted.
- Presence packets may include a random anonymous per-account ID (`accountID`), character details, language, and approximate world position. Compatible addons should handle this data minimally and avoid logging or redistributing it.
