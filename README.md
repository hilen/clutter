# Clutter

Clutter maps disk usage on Linux and Apple silicon Macs. Select a disk
or open a folder. Click a ring or list row to enter a folder and the
center to go up. The gap represents free space. Hidden space is the
difference between used space and the completed scan.

Use the plus button, drag or the context menu to collect entries.
Clear restores them to the map. Delete asks for confirmation and removes
the selected files permanently. It skips the Trash. The scan counts hard
links once and treats symbolic links as entries.

## Build

Use [Hilen](https://github.com/hilen/hilen) with directory streams,
checked removal and mounted volume support. Install a matching
[graphics runtime](https://github.com/hilen/hilen/blob/main/docs/roadmap/graphics.md).
The local [updater](https://github.com/hilen/updater) dependency expects
the app at `apps/clutter` and the library at `libs/updater` under the same
parent. The language checkout for Linux packaging is `hilen` under that parent.

`make build` produces `target/clutter`. Pass a folder as an argument
to open it. Set `CLUTTER_HEADLESS=1` to print the scan without opening a
window. With no arguments this mode lists disks. Use `--disk` followed
by a mount path for a volume scan.

## Tests and packaging

Run `make test` for scanner, deletion and view tests. The deletion tests
create disposable directories. Run `hl test release` for manifest tests.

`make package-mac` builds an ad hoc signed app and disk image.
`make package-linux` needs Docker, the native graphics archives for its
processor and the packaging tools listed in [tools.sha256](release/tools.sha256).
The build reads them from `target/linux-tools/<architecture>` or downloads
them with the [GitHub CLI](https://cli.github.com/). Use `LINUX_GRAPHICS`
to select a different graphics directory. Run `make check-linux-package`
on each architecture to install and exercise the packages in Debian.

Collect the Mac and both Linux builds in `dist`. `make verify-release`
checks them using a temporary key. `make release-manifest` requires the
matching `CLUTTER_UPDATE_KEY` and writes the download and update manifests.
Neither command uploads files.
