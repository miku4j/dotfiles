# Compact System Monitor

Source package for Plasma 6. Display: `T51 C14 G20 R80 D24.11 U0.50`.
T is GPU temperature in °C; C/G/R are CPU/GPU/physical RAM percentages;
D/U are download/upload in decimal MB/s. Samples update every second.
Unavailable GPU values display `-`.

AMD metrics use sysfs; NVIDIA requires `nvidia-smi` from the matching driver.
Network rates sum active physical interfaces, excluding virtual interfaces.
Requires Python 3, Plasma 6, Plasma 5 Support, and KSysGuard sensors.

From the dotfiles repository, run as your desktop user:

```bash
bash utils/install-panel-monitor.sh
```

This installs or upgrades directly from source: no archive is required.
The CachyOS setup script also runs this installer for its target user.
Add **Compact System Monitor** using panel Edit Mode → Add Widgets and drag
it into place. Log out and back in after upgrades to refresh cached QML.

To build a shareable archive from this directory:

```bash
zip -r /tmp/compact-system-monitor.plasmoid metadata.json contents -x '*/__pycache__/*'
```
