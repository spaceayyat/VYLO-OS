# Notice

What the MIT [LICENSE](LICENSE) covers, and what it does not.

## Covered by the MIT licence

The source in this repository: the desktop (`desktop/`, `shared/`), the scripts,
tests and workflows, the image description and the files copied into the system
(`image/`), the packaging, the documentation and the VYLO logo files in
`assets/brand`.

## Not covered

| What | Position |
| --- | --- |
| **Cosmos wallpapers** (`assets/wallpapers`, and the enlarged copies built from them) | **The authors and licences are not known.** They were supplied by the project owner. They are not under the MIT licence and must not be redistributed in a public release until each one is confirmed or replaced. See [assets/wallpapers/README.md](assets/wallpapers/README.md). |
| **Fonts** | Space Grotesk is wanted for the desktop but its font file has not been added; the desktop uses system fonts until it is. JetBrains Mono comes from Fedora and keeps its own licence (SIL OFL). |
| **Trademarks** | "Fedora" and the Fedora logo belong to Red Hat, Inc.; "Steam" to Valve; "Spotify" to Spotify AB; "Discord", "Telegram", "Signal" and other names to their owners. They appear only to name the software. VYLO OS is not affiliated with or endorsed by any of them. Fedora has rules for remixes; VYLO OS has its own name and logo; the Fedora remix rules have not been reviewed in full, and Fedora packages that come with the base system keep their own branding, so review them before a public release. |

## Software inside the ISOs

An ISO is a collection of other people's software (the Linux kernel, Fedora
packages, Qt, kitty, foot and more). Each package keeps its own licence, which
you can read with `rpm -qi PACKAGE` and `rpm -qL PACKAGE` on an installed system.
The desktop uses Qt 6 and layer-shell-qt, which are free software under the
LGPL and similar licences and are linked dynamically.

## Software installed by "Get apps"

"Get apps" installs programs from the Fedora repositories and from Flathub only
when someone ticks them; none of them is part of the ISO. Several are
proprietary (Steam, Spotify, Discord, Visual Studio Code's Microsoft build and
others). By installing one you accept its own licence and terms. The list is in
[apps.catalog](image/config/rootfs/usr/share/vylo/apps.catalog).

## Changing the licence

The licence of the repository is the owner's decision. MIT was chosen because it
is simple and compatible with everything the project links to. If it is ever
changed, change `LICENSE`, the `License:` line in `packaging/vylo-pip.spec`, the
`licenses` label in `image/Containerfile` and the `License` entries in the
metadata files together; `tests/unit/test_repo_layout.sh` checks they agree.
