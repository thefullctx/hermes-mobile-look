# Hermes Mobile Look

Give Hermes Desktop an iPhone-inspired sidebar and composer. Switch between the two layouts in **Settings → Appearance → Mobile look**.

## Install on an Apple Silicon Mac

This preview works with a Git checkout of Hermes Desktop at a supported revision below. It requires the existing Hermes build tools. No GitHub account is required.

Save your work, quit Hermes Desktop and run this command in Terminal.

```bash
curl -fsSL https://raw.githubusercontent.com/thefullctx/hermes-mobile-look/main/install.sh | bash
```

Reopen your source-managed Hermes Desktop. If you use Classic, switch to the redesigned interface first.

- **Mobile look off** keeps the standard desktop appearance. This is the initial setting.
- **Mobile look on** shows chats in a tree under each agent, followed by project folders. Group chats sit at the bottom. The composer expands as you type.
- **Icon rail** starts hidden. Open Settings from the gear above the chats to bring it back.

The switches take effect immediately. Turning Mobile look off leaves the extension installed.

## Compatibility

| Hermes revision | Verification |
| --- | --- |
| `064c0c9df2` | Packaged on Apple Silicon, full UI tests, sidebar and Settings verified in the app |
| `a6a705983d` | Packaged on Apple Silicon, toggle and rail verified in the app |
| `5ed9f859d0` | Patch round trip and focused source tests |

The installer checks the exact source revision, verifies a SHA-256 checksum and applies a reversible patch to a clean checkout. It runs the Hermes local build and signing process, which can take several minutes. The patch stays in your source checkout. **Remove it before updating Hermes.** Standalone DMG installations are unsupported.

The default checkout is `~/.hermes/hermes-agent`. Set `HERMES_SOURCE` to select another supported checkout. To check compatibility without building, append ` -s -- --check` after `bash` in the install command. You can also inspect [install.sh](install.sh) or run it from a local clone.

## Remove

Switch Mobile look off, quit Hermes Desktop and run this command.

```bash
curl -fsSL https://raw.githubusercontent.com/thefullctx/hermes-mobile-look/main/install.sh | bash -s -- --uninstall
```

Removal reverses the matching source patch and rebuilds Desktop. Review any edits to patched files before removal. If the build fails, the installer attempts to undo the source changes from that run.

An unofficial extension for [Hermes Agent](https://github.com/NousResearch/hermes-agent) by Nous Research. Distributed under the [MIT license](LICENSE).
