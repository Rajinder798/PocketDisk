# PocketDisk

![PocketDisk: an Android phone connected by USB, shown as a drive on a PC](docs/social-preview.png)

**Your phone's free space as a real Windows drive. No root.**

Use your Android phone as an external drive for your Windows PC, over a USB cable.

The phone runs a small iSCSI server in Termux. Windows connects with its built-in iSCSI Initiator over USB tethering, and shows the disk as a normal NTFS drive.

> **Status: experimental.** Connecting and formatting a 215 GB disk has worked on a Xiaomi 14 with a Windows PC. The same disk has also been opened from an Ubuntu laptop. Long-term reliability has not been tested. Do not keep your only copy of anything on it.

## Speed

One test on a Xiaomi 14 over USB tethering, using Windows `winsat disk -seq`:

| Sequential | Speed |
|---|---|
| Read | 40.9 MB/s |
| Write | 19.6 MB/s |

This is slower than a typical external SSD. Expect long install and load times with large games. Random read/write speed was not measured, and results will vary with phone, cable and USB port.

## First-time setup

1. Install [Termux](https://f-droid.org/packages/com.termux/) from F-Droid.
2. Download `pocketdisk.zip` from [Releases](../../releases) to your phone, then in Termux:

        termux-setup-storage
        pkg install -y unzip net-tools
        unzip -o ~/storage/downloads/pocketdisk.zip -d ~

3. Turn off mobile data (otherwise the PC may use it), connect USB and enable USB tethering.
4. On the phone, start the server. `64` is the disk size in GB, used only the first time:

        bash ~/pocketdisk/auto.sh 64

   It prints the phone IP and then `Running`.
5. On the PC, in an **Administrator** PowerShell, with that IP:

        $ip = "PHONE_IP"
        $iqn = "iqn.2026-12.local.phonedisk:disk0"
        Start-Service MSiSCSI
        New-IscsiTargetPortal -TargetPortalAddress $ip
        Connect-IscsiTarget -NodeAddress $iqn

6. **First time only**, format the new disk. Check that `$d` shows one RAW disk of the size you chose before running the last two lines:

        $d = Get-IscsiSession | Get-Disk
        $d
        $d | Initialize-Disk -PartitionStyle GPT
        $d | New-Partition -UseMaximumSize -AssignDriveLetter | Format-Volume -FileSystem NTFS -NewFileSystemLabel PocketDisk

## Every time after that

Run `bash ~/pocketdisk/auto.sh` on the phone, then connect with step 5. **Never format again.**

`windows/` has `PocketDisk-Connect.bat` and `PocketDisk-Disconnect.bat` (run as administrator). They are not yet tested.

## Disconnect before unplugging

Close apps using the drive, then:

    Disconnect-IscsiTarget -NodeAddress "iqn.2026-12.local.phonedisk:disk0" -Confirm:$false

Then press Ctrl+C in Termux.

## Linux

Tested on Ubuntu with `open-iscsi`, using a disk that was first formatted on Windows. The server needs no changes. Speed on Linux has not been measured.

**Disconnect any Windows PC first.** Two computers using the disk at once can corrupt it. Start the server on the phone as usual, then on Linux, with the phone's IP:

    sudo apt install open-iscsi
    IP=PHONE_IP
    sudo iscsiadm -m discovery -t sendtargets -p $IP
    sudo iscsiadm -m node -T iqn.2026-12.local.phonedisk:disk0 -p $IP --login
    lsblk -e7 -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS

The disk may take a few seconds to appear. Find its `ntfs` partition (for example `sda2`). **Do not format it.** If your desktop has not mounted it already, mount it (replace `sdX2`):

    sudo mkdir -p /mnt/pocketdisk
    sudo mount -o uid=$(id -u),gid=$(id -g) /dev/sdX2 /mnt/pocketdisk

Before unplugging:

    sudo umount /dev/sdX2
    sudo iscsiadm -m node -T iqn.2026-12.local.phonedisk:disk0 -p $IP --logout

Then press Ctrl+C in Termux.

## Keep Termux alive

Android may close Termux in the background, which drops the drive. To reduce the chance:

- In Android settings, set Termux's battery use to **No restrictions** (the wording varies by phone).
- Lock Termux in the recent apps screen so "clear all" skips it.
- `start.sh` already takes a wake lock. Keep the Termux notification showing.
- See [dontkillmyapp.com](https://dontkillmyapp.com) for steps for your phone brand.

Always disconnect on the PC before closing Termux.

## Limits and risks

- No password. Use it only over your own USB connection.
- Unplugging while connected, or a full phone, can corrupt the disk.
- Uninstalling Termux or clearing its data deletes the disk.
- Slower than a real SSD.

## Build

    bash build.sh

Needs git, zip and Go 1.24 or newer.

## Credits and license

Built on [gotgt](https://github.com/gostor/gotgt). Apache License 2.0; see `LICENSE` and `NOTICE`.
