# Steam Proton Multiuser
A simple Linux script to run Steam in a mounted namespace in order to bind 'compatdata' folders to each users home Steam directory while keeping binaries 'common' to a shared library.

### Why?
Steam has done amazing things for gaming on Linux, but Proton still doesn't take care of a specific scenario. If you have more than one users on your computer and you try to run games that are on a shared location through Proton, you will notice that only the first one to run the game "locks" the compatdata game files. This is due to how access control in Linux works, but even if you were to give everyone access you would still share the same save-files, mods, settings, external accounts (EA, Rockstar, Ubisoft etc.).
You can either:
- Install all Proton-run games in each users home library, separating the save files. This means a game that is 80GB will need to take up that space twice, resulting in 160GB.
- Manually set access control to everyone and share the per-user save files etc.
- Wait until Proton gets updated to handle this.
- Or... Employ some Linux namespace tricks using this script while we wait for official support!

This script does *not* break your installation, and runs Steam inside a "bubble" that mounts your shared libraries 'compatdata' directory to the home directory for the user who runs it. It explicitly does not mount *shadercache*, *common*, *downloading* or *temp* as these are all directories with non-personal data that can and should be shared by users. A proper set up shared directory should utilise Linux group access.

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

## Download and install steam-proton-multiuser
Install.sh installs the script to ~/.local/bin
```
git clone steam-proton-multiuser
cd steam-proton-multiuser
chmod +x ./install.sh
./install.sh
```
Adding libraries after startup will require a restart of the client as it maps the directories at startup.

## IMPORTANT! User permissions

The Steam user must be allowed to create unprivileged user namespaces.
On Linux Mint/Ubuntu systems, the account needs to be an administrator account during the first run and i do not know why, I only know that it works .
The script itself ***does not*** require sudo and ***should not*** be run with sudo or as root.

1. Temporarily make the user an Administrator
2. Reboot
3. Run the script
4. Revert the user to a regular account
5. Reboot

After setup, the script should always be able to run regardless of account level and, again, ***NEVER*** as sudo or root.

## Run Steam with multi-user compatdata namespaces
(Assuming you've added ~/.local/bin to your PATH env var!)
```
steam-proton-multiuser
```
## ...or run Steam as normal
```
steam
```
