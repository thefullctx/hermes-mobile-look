# Hermes Mobile Look

Add an iPhone-inspired layout to your existing Hermes Desktop. This unofficial extension adds **Settings → Appearance → Mobile look** to the redesigned interface. It starts off. Turn it on for a flat canvas, round controls, agent conversation trees and an expanding composer. The icon rail starts hidden. Use the gear above the chats to reach Settings, where you can bring the rail back.

## Install on Apple Silicon

This private preview requires GitHub CLI access to this repository, Git, and an existing source-managed Hermes Desktop with working local build tools. Save your work and quit Desktop before installing. The build can take several minutes.

```bash
gh repo clone thefullctx/hermes-mobile-look hermes-mobile-look && bash hermes-mobile-look/install.sh
```

Reopen your source-managed Hermes Desktop and switch on **Mobile look** in **Settings → Appearance**. Use the redesigned interface if you currently use Classic. Keep the cloned folder for removal.

## Compatibility

The installer checks the exact Hermes source revision and requires a clean checkout. It applies a reversible source patch and invokes Hermes Desktop's own local build and signing process. It leaves local source changes in place, so remove the patch before updating Hermes. It does not patch a standalone DMG or create a separate app.

| Hermes revision | Verification |
| --- | --- |
| `a6a705983d` | Packaged on Apple Silicon, toggle and rail verified in the app |
| `5ed9f859d0` | Patch round trip and focused source tests |

The default checkout is `~/.hermes/hermes-agent`. Set `HERMES_SOURCE` to select another supported checkout. Check compatibility without building with `bash hermes-mobile-look/install.sh --check`.

## Remove

Switch Mobile look off, quit Hermes Desktop and run the following from the directory where you cloned this repo.

```bash
bash hermes-mobile-look/install.sh --uninstall
```

Removal reverses the matching source patch and rebuilds Desktop. If you have edited patched files, review your changes before removal. A failed build triggers an attempt to reverse the source changes made by that run.

Based on [Hermes Agent](https://github.com/NousResearch/hermes-agent) by Nous Research. Distributed under the [MIT license](LICENSE).
