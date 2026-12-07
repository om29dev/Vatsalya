# Security Policy

## Supported Versions

| Version | Supported |
| ------- | --------- |
| `stable` branch (1.0.x) | Yes |
| `main` branch (development) | Best-effort |

## Data Privacy & Offline-First Architecture

Vatsalya is designed as an **offline-first** application:
- Maternal and infant health records, reminders, and journals are stored locally on-device using encrypted/sandboxed local storage (Hive, SQLite, SharedPreferences).
- No health data is transmitted to external servers by default.
- Optional AI features (Gemini) only transmit user-initiated queries when the user explicitly configures their own API key in Settings.

## Reporting a Vulnerability

If you discover a security vulnerability in Vatsalya, please report it responsibly:
1. **Do not** open a public GitHub issue for security vulnerabilities.
2. Use GitHub's **Private Vulnerability Reporting** ("Security" tab -> "Advisories" -> "Report a vulnerability") or contact the repository maintainer directly.
3. Include a clear description, steps to reproduce, and potential impact.

We will acknowledge receipt within 48 hours and provide a remediation timeline once verified.
