# am64_openamp

Bringup of PHYTC-3P-KIT-AM64.

![](https://dam.ti.com/transform/d99ef619-09cb-4a78-902c-aa8420ee15ff/PHYTC-3P-KIT-AM64-board-angled)

| Line | Newest release | Yocto |Build container |
| - | - | - | - |
| PD25.2.y | PD25.2.1 | Scarthgap 5.0 | yocto-ubuntu-22.04:phy8 |
| PD26.1.y | PD26.1.0 | Wrynose 6.0 (used here) | yocto-ubuntu-26.04:phy1 |

The goal is to have a slim development environment which allows to
* run python apps on A53 cores
* run Zephyr apps on the R5F/M4F cores
* route the console output of R5F/M4F to linux
* livecycle and communication using OpenAMP

Secondary goals are
* Yocto build which supports development/debugging on the board (git, vsstudio, docker)
* Debugging on the R5F/M4F cores
* Test deployment via ssh/rauc
