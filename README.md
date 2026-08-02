# Steam Proton Multiuser
A simple Linux script to run Steam inside a wrapper using a mounted namespace, allowing shared Steam libraries while providing each user with access to the shared Proton `compatdata` directory without changing the host filesystem.

## Table of Contents

- [How it works](#how-it-works)
- [Prerequisites](#prerequisites)
- [Download and installation](#download-and-install)
- [Why use this wrapper?](#why-this-exists)
- [Troubleshooting](#troubleshooting)

### How it works
Steam:

```text
/srv/steam
 └── steamapps
     ├── common       shared
     └── compatdata   owned by first user
```

Steam Proton Multiuser:

```text
/srv/steam
 └── steamapps
     ├── common       shared
     └── compatdata   shared source

/home/alice/.steam
 └── steamapps
     └── compatdata → bind mounted

/home/bob/.steam
 └── steamapps
     └── compatdata → bind mounted
```
The script:
1. Creates a user and mount namespace using unshare.
2. Finds Steam libraries from libraryfolders.vdf.
3. Locates compatdata in the shared library.
4. Bind mounts it into each user's Steam library.
5. Starts Steam inside the namespace.

The host filesystem is unchanged.

This script also does not modify your Steam installation. It creates a temporary mount namespace that mounts your shared libraries `compatdata` directory to the home directory for the user who runs the script. It explicitly does not mount `shadercache`, `common`, `downloading` or `temp` as these are all directories with non-personal data that can and should be shared by users. A proper set up shared directory should utilise Linux group access.

## Prerequisites

This has only been tested on a freshly installed Linux Mint 22.3 'Zena', using the official repository to download Steam (No Flatpaks!) Different distributions might handle namespaces and certain commands differently.
Every user needs to run the script every time they want to start Steam, instead of running Steam the usual way.

#### 1. Install and run Steam, configure your account. (Or have a pre-existing Steam setup)
```
apt install steam
steam
```

#### 2. Verify user namespaces
Run 'id' in a user namespace to see that you get root uid and gid inside the namespace 
```
unshare --user --map-root-user id
```
Expected response:
```
uid=0(root) gid=0(root) groups=0(root) [...]
```
#### 2a. Fix user namespaces
If your distribution disables unprivileged user namespaces, enable them:
```
echo 'kernel.unprivileged_userns_clone=1' | sudo tee /etc/sysctl.d/00-local-userns.conf
sudo service procps restart
```

#### 3. Optional: VDF parser
The script includes parsing Valve VDF-files using python, which _might_ be functioning better than 'grep' if Steam changes the format in further updates.

```
sudo apt install python3-vdf
```

## Download and install
Install.sh installs the script to ~/.local/bin
```
git clone https://github.com/skisbit/steam-proton-multiuser
cd steam-proton-multiuser
chmod +x install.sh
./install.sh
```
Adding libraries after startup will require a restart of the client as it maps the directories at startup.

*The install script and the wrapper itself ***does not*** require sudo and ***should not*** be run with sudo or as root.*

### Run Steam with multi-user compatdata namespaces
(Assuming you've added ~/.local/bin to your PATH env var!)
```
steam-proton-multiuser
```
### ...or run Steam as normal
```
steam
```
### Replace the desktop shortcut
Open your dekstop shortcut in your favorite edtior
`find ~/ -name *.desktop | grep steam`
Then change
```ini
Exec=/usr/bin/steam %U
```
to
```ini
Exec=~/.local/bin/steam-proton-multiuser %U
```
This wrapper-script passes arguments onwards to the wrapped steam client, so you can change the other shortcut entries as well, example:
```ini
Exec=steam steam://open/games
```

## Why this exists
Steam has done amazing things for gaming on Linux, but Proton still doesn't take care of a specific scenario. If you have more than one users on your computer and you try to run games that are on a shared location through Proton, you will notice that only the first user to run the game creates the Proton prefix files with their own ownership and permissions, preventing other users from modifying them. This is due to how access control in Linux works, but even if you were to give everyone access you would still potentially share the same save-files, mods, settings, external accounts (EA, Rockstar, Ubisoft etc.).
You can either:
- Install all Proton-run games in each users home library, separating the save files. This means a game that is 80GB will need to take up that space twice, resulting in 160GB.
- Manually set access control to everyone and share the per-user save files etc.
- Wait until Proton gets updated to handle this.
- Or... Employ some Linux namespace tricks using this script while we wait for official support!

## Troubleshooting
### Limitations
- The same Proton prefix should not be used by multiple users simultaneously, close steam or log out when another user wants to play.
- Some games store saves or settings outside of `compatdata`; those locations are not modified by this script.
- Steam must be started through `steam-proton-multiuser` for the namespace mounts to exist.
### Common Issues

#### Steam or a game won't start

This is usually caused by stale temporary files that the current user cannot modify or remove. While this should no longer be a common issue, it can still happen occasionally.

Remove the stale files as the user that owns them (or with `sudo` if necessary), then try launching Steam again.

#### Steam created a `compatdata` directory in the shared library

This is expected behavior.

The wrapper requires the directory to exist so it can be mounted correctly. Under normal circumstances, the directory itself should remain empty.

#### Steam populated the shared `compatdata` directory with game ID folders

This usually means the `compatdata` directory was created **after** the wrapper attempted to mount it.

Simply restart the wrapper. The mount should work correctly on the next launch, and you can safely delete any game ID directories that were created in the shared `compatdata` directory.

#### Steam reports **"Disk write error"**

This is most commonly caused by incorrect permissions on the shared Steam library.

A recommended setup is to:

* Create a shared group (for example, `steam-share`).
* Add all users who should access the library to that group.
* Make the shared library owned by that group.
* Set the library's permissions to `2770` so new files inherit the correct group automatically.

This configuration allows all intended users to read and write to the shared library while preserving consistent ownership.
