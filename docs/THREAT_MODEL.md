# Threat model

The implemented PIN reduces casual access after app restart, lifecycle backgrounding, and repeated guessing. Cooldown metadata survives process restarts through secure storage. It does not protect a rooted/compromised device, a device with an unlocked filesystem, memory inspection, screenshots taken by external cameras, or historical unencrypted database copies.

Security events, recovery keys, biometrics, encrypted database migration, and Android `FLAG_SECURE` remain unimplemented and must be treated as future work rather than implied protection.
