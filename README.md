# Steam Proton Multiuser
A simple linux script to run steam in a mounted namespace in order to bind 'compatdata' folders to each users home steam directory while keeping binaries 'common' to a shared library.

## Prerequisites

#### 1. Install and run steam, configure your account. (Or have a pre-existing steam setup)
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
The script includes parsing Valve VDF-files using python, which _might_ be functioning better than 'grep' if steam changes the format in further updates.

```
sudo apt install python3-vdf
```




## Download and install steam-proton-multiuser
Install.sh installs the script to ~/.local/bin
```
git clone steam-proton-multiuser
cd steam-proton-multiuser
./install.sh
```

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
```
steam-proton-multiuser
```
## Run Steam as normal
```
steam
```
