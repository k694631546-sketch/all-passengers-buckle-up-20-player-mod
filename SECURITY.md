# Security Policy

## Supported versions

Security fixes are provided for the latest released version of TJ20Plus (currently **2.0.0**). Older releases are not maintained.

## Reporting a vulnerability

Please **do not** open a public issue for a security problem.

Use GitHub’s private vulnerability reporting:

1. Open the repository’s **Security** tab.
2. Choose **Report a vulnerability**.
3. Describe the affected version, impact, reproduction steps and any suggested fix.

If private reporting is unavailable, contact the maintainer through the GitHub profile [@k694631546-sketch](https://github.com/k694631546-sketch) without including exploit details in a public post.

Please give the maintainer a reasonable opportunity to respond before public disclosure. Good-faith reports are welcome, and the project will credit reporters if they wish.

## Scope and threat model

TJ20Plus is a local, unsigned mod for the Steam demo. It loads through RE-UE4SS and includes a small .NET Framework helper that edits two checked constants in the game process’s own memory. The helper source is included for audit.

In scope examples:

- the installer or uninstaller writing/removing unintended files or requiring unnecessary privileges;
- the helper bypassing its signature/range checks or writing outside the intended game process;
- memory-safety issues in the helper or ModMenu changes;
- release artifacts not matching the published repository or checksums;
- a plugin/hotkey change that allows untrusted remote code or command execution.

Out of scope:

- the game developer’s own server, Steam account security or game binaries;
- third-party UE4SS issues not caused by TJ20Plus (report those upstream);
- using the mod against the game’s terms of service or in unintended online contexts;
- antivirus reputation false positives on a newly published unsigned binary — report them in a normal issue so we can document the hash, but do not publish sensitive details.

## Safe-use notes

- Download releases only from this repository’s Releases page or a mirror that publishes the same SHA-256.
- Verify the ZIP hash before running it if you obtained it from a third party.
- The installer needs no administrator rights for a normal user Steam library and makes no network calls.
- When reporting logs or screenshots, remove Steam names, SteamIDs and invite tokens.
- If you suspect your downloaded copy was tampered with, delete it, do not run it, and open a private security report.
