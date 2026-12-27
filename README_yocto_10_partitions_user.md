# Partitions and user

Implemented in `yocto-workdir/sources/meta-productxy`:

| File | Purpose |
|---|---|
| `files/partup/layout-rauc-k3-app.yaml` | partition layout |
| `recipes-images/images/phytec-headless-image.bbappend` | selects the layout, mounts `/home/app` |
| `recipes-core/app-user/` | user `app`, ssh login, sudo |

## Partitions

The layout requires `DISTRO=ampliphy-rauc`. With `DISTRO=ampliphy` there is only `boot` and `root`,
and `/home/app` is a directory in the root filesystem.

It is PHYTEC's RAUC layout (`meta-phytec/files/partup/layout-rauc-k3.yaml`) with an additional partition `app`:

| Device | Label | Size | RAUC slot / mount point |
|---|---|---|---|
| `mmcblk0p1` | `boot0` | 128 MiB | `boot.0`: Linux system A |
| `mmcblk0p2` | `boot1` | 128 MiB | `boot.1`: Linux system B |
| `mmcblk0p3` | `config` | 64 MiB | `/mnt/config`: RAUC state, configuration |
| `mmcblk0p4` | - | - | extended partition, contains p5 to p8 |
| `mmcblk0p5` | `root0` | 2 GiB | `rootfs.0`: Linux system A |
| `mmcblk0p6` | `root1` | 2 GiB | `rootfs.1`: Linux system B |
| `mmcblk0p7` | `artifacts` | 1 GiB | `/mnt/artifacts`: RAUC artifacts, updated independently of the root filesystem |
| `mmcblk0p8` | `app` | remaining space | `/home/app`: persistent application data |

* `/home/app` is shared by system A and B: it survives an update, but it is also not rolled back.
* RAUC updates the slots, not the partition table. Changing the layout requires reflashing the eMMC,
  which erases `/home/app`.
* `/home/app` is mounted with `nofail`: Linux boots even if the partition is damaged.
  A systemd service which uses the data needs `RequiresMountsFor=/home/app` and `After=app-home-setup.service`.
* On boot, `app-home-setup.service` sets the owner of `/home/app` and creates `.profile` and `.bashrc` if missing.

## User `app`

* Fixed uid/gid 1000, as system A and B share the files in `/home/app`.
* Serial console: login with hardcoded password `secret`.
* ssh: login with ssh key only, the password is not accepted.
* `sudo` without password. Whoever has the private key or access to the serial console has root access.

### ssh key

* Private key `id_rsa`: stays on the PC in `~/.ssh/`. Never add it to a repo or to the image.
* Public key `id_rsa.pub`: set it in `yocto-workdir/build/conf/local.conf`, which is not tracked in git.
  Separate several keys with `;`. Without a key, the build prints a warning and ssh login as `app` is not possible.

```bash
echo "APP_AUTHORIZED_KEYS = \"$(cat ~/.ssh/id_rsa.pub)\"" >> yocto-workdir/build/conf/local.conf
```

Repeat this after `build/conf/` was regenerated.

The image stores the keys in `/etc/ssh/authorized_keys/app`, so login works even if `/home/app` is not mounted.
Keys in `/home/app/.ssh/authorized_keys` are accepted too.

### ssh fingerprint (host key)

The image contains a fixed host key (`recipes-core/ssh-host-key/`), so the fingerprint stays the same after
reflashing and RAUC updates. Without it, every new system generates its own key.

Create the key once and keep it, a new key is a new fingerprint:

```bash
ssh-keygen -t ecdsa -N '' -C am64xx -f ~/.ssh/am64xx_ssh_host_ecdsa_key
echo "SSH_HOST_ECDSA_KEY_FILE = \"$HOME/.ssh/am64xx_ssh_host_ecdsa_key\"" >> yocto-workdir/build/conf/local.conf
```

Repeat the second line after `build/conf/` was regenerated.

* The private key is not in any repo, but it is in the images: whoever has an image can impersonate the board.
* All boards with this image have the same fingerprint. For development only, not for delivery to customers.

On the PC, once. `HostKeyAlias` makes ssh check the key independent of the IP address:

```bash
echo "am64xx $(cat ~/.ssh/am64xx_ssh_host_ecdsa_key.pub)" >> ~/.ssh/known_hosts
cat >> ~/.ssh/config <<'EOT'

# am64_openamp: add the IP addresses used by the board
Host am64xx.local 192.168.1.225
    HostKeyAlias am64xx
    CheckHostIP no
EOT
```

## Build

As in [README_yocto_40_build.md](README_yocto_40_build.md), but with the RAUC distro:

```bash
export DISTRO=ampliphy-rauc
bitbake phytec-headless-image    # .partup: initial flashing of the eMMC
bitbake phytec-headless-bundle   # .raucb: update
```

The result is written to `yocto-workdir/build/deploy-ampliphy-rauc/images/phyboard-electra-am64xx-2/`.

## Verify on the board

```bash
cat /proc/partitions
df -h /home/app    # has to show /dev/mmcblk0p8
systemctl status app-home-setup.service
sudo rauc status
```
