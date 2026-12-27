# Hardware - Overview

PHYTEC PHYTC-3P-KIT-AM64: module phyCORE-AM64x (PCM-072) on carrier board phyBOARD-Electra (PBA-C-25).

[quickstart](https://docs.phytec.com/projects/yocto-phycore-am64x/en/bsp-yocto-ampliphy-am64x-pd23.2.1/quickstart/index.html)

[phycore-am64x-industrial-communication-kit](https://www.phytec.de/produkte/development-kits/phycore-am64x-industrial-communication-kit/)

[schematics](downloads/phyCORE-AM64x/Carrier_Board/Hardware/Schematics/PBA-C-25-1566-2-009_release.pdf)

[X28, pins](downloads/phyCORE-AM64x/Carrier_Board/Hardware/Component Placement/ComponentPlacement_PBA-C-25_1566.2_combined.pdf)

[zephyr](https://docs.zephyrproject.org/latest/boards/phytec/phyboard_electra/doc/index.html)

[pinmuxing](https://pinmux.phytec.com/)

## My board

| Item | Value | Source |
|---|---|---|
| Chip | TI AM64x, **GP** (not HS-FS) | boots with the GP firmware, not with the HS-FS firmware, see below |
| Chip revision (SR1.0 / SR2.0) | TODO | U-Boot, line `SoC:` |
| Module part number | TODO: `PCM-072-...` | label on the module |
| eMMC | 16 GB (14.8 GiB), type `S0J56X` | Linux boot log |
| Module serial number | TODO | label on the module |
| Module PCB | TODO: `1565.x` | printed on the module |
| Carrier board PCB | TODO: `1566.x` | printed on the carrier board |
| Carrier board serial number | TODO | label on the carrier board |
| MAC address `end0` | TODO | Linux |

### Read the values

On the board, as `root`:

```bash
phytec_eeprom_flashtool read -som PCM-072           # module variant
phytec_eeprom_flashtool read-serial -som PCM-072    # serial number, only if PHYTEC stored it
cat /sys/class/net/end0/address
free -m
cat /sys/block/mmcblk0/size                         # eMMC, unit 512 bytes
```

Do not use the `write` and `add-...` commands of `phytec_eeprom_flashtool`: they change the identification data of the module.

## GP versus HS-FS

`tiboot3.bin` contains TI's system firmware, which has to match the chip:

| Chip | `tiboot3.bin` |
|---|---|
| **GP** (my board) | `tiboot3-am64x-gp-phycore-som.bin` |
| HS-FS, SR2.0 | `tiboot3-am64x_sr2-hs-fs-phycore-som.bin`, default of the BSP for `MACHINE=phyboard-electra-am64xx-2` |
| HS-SE, SR2.0 | `tiboot3-am64x_sr2-hs-phycore-som.bin`, `MACHINE=phyboard-electra-am64xx-3` |

The default of the BSP does not boot on my board:

```
k3_system_controller sysctrler: k3_sysctrler_start: Boot Notification response failed. ret = -110
Firmware init failed on rproc (-110)
```

Therefore `meta-productxy/recipes-bsp/u-boot/u-boot-phytec_%.bbappend` selects the GP version for all images:
MicroSD (`.wic.xz`), eMMC (`.partup`) and RAUC bundle (`.raucb`).
These images do not boot on a board with a HS-FS chip: remove the file and rebuild for such a board.

## Module variant

The BSP names `PCM-072-42F2DE11I.A0` for `phyboard-electra-am64xx-2`. My board is a different variant, as it has 16 GB eMMC (code `C`).
To be compared with the label of my board:

| Code | Meaning |
|---|---|
| `4` | Cortex-R5F: 2x dual core |
| `2` | Cortex-A53: dual core |
| `F` | processor feature set F |
| `2` | 2 GB DDR4 |
| `D` | 32 GB eMMC |
| `E` | 64 MB octal NOR flash |
| `1` | Gigabit Ethernet PHY |
| `1` | external RTC |
| `I` | industrial temperature range |

## Connectors

| Connector | Function |
|---|---|
| X5 | power supply 12 V (kit: 12 V / 2 A) |
| X20 | micro-USB, debug UART: Linux console and MCU domain |
| X6 | Ethernet `ETH0`: `end0`, DHCP only, `am64xx.local` |
| X7 | industrial Ethernet 1: `end1`, 192.168.4.11 and DHCP |
| X8 | industrial Ethernet 2: `end2`, 192.168.5.11 and DHCP |
| X10 | mini PCIe |

## Boot switches

Change only with power off (`1` = ON, `S10` always ON):

| Boot from | S3 (1-8) | S4 (1-8) |
|---|---|---|
| MicroSD (default) | `1100 0010` | `0100 0000` |
| eMMC | `1101 0010` | `0000 0000` |

## References

* `downloads/phyCORE-AM64x/SOM/Hardware/Hardware Manuals/`: hardware manual L-860e.A7
* `downloads/phyCORE-AM64x/Carrier Board/Hardware/Schematics/`: schematic of PCB 1566.2
* https://docs.phytec.com/projects/yocto-phycore-am64x/en/latest/
