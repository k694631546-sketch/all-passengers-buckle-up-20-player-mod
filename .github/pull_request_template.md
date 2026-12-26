## Summary

<!-- What changed, and why? Link related issues with "Fixes #123". -->

## Type of change

- [ ] Bug fix
- [ ] New feature / enhancement
- [ ] UI, translation or documentation
- [ ] Installer, release tooling or CI
- [ ] Helper / memory patch (explain signature and safety checks below)

## How it was tested

<!-- Be specific: real game build, OS, what you clicked/pressed, what the logs showed. -->

- Game build tested: <!-- e.g. 1.0.0-27472029, or "not tested on the game" -->
- [ ] Chinese panel tested
- [ ] English panel tested
- [ ] Apply / Reset and restart persistence tested
- [ ] Hotkey capture, cancel and persistence tested
- [ ] Install and uninstall tested (preferably on a disposable fake game directory)
- [ ] `tools/build.ps1` succeeds (if helper source changed)
- [ ] `tools/package.ps1` succeeds

## Screenshots or logs

<!-- UI changes: include cropped Chinese and English screenshots. Logs: redact Steam names/IDs. -->

## Checklist

- [ ] My contribution is original or compatible with the repository's MIT License, and I have kept third-party credits and licenses intact.
- [ ] No game executables, pak files, extracted assets, object dumps, personal logs or test-only hooks are included.
- [ ] Runtime text files are UTF-8 without BOM; PowerShell installer scripts remain Windows PowerShell 5.1-safe.
- [ ] New user-facing strings exist in both Simplified Chinese and English.
- [ ] Documentation / CHANGELOG / TEST_REPORT updated where behaviour changed.
- [ ] I agree to follow the Code of Conduct.
