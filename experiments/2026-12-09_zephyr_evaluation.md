# Zephyr OpenAMP evaluation

Investigation state as of 2026-12-09. No firmware or Yocto configuration was changed.

## Summary

The checked-out TI Yocto layer has a recipe for a prebuilt Zephyr OpenAMP resource-table demo targeting the AM64 MCU M4F core. The sample is a plausible starting point for Linux-to-Zephyr RPMsg testing, but the default PHYTEC headless image already installs another M4F firmware under the same firmware alias. Also, the upstream OpenAMP documentation lists TI SK-AM64B and PocketBeagle 2, not PHYTEC phyBOARD-Electra, so PHYTEC-board operation is not confirmed.

## Local Yocto findings

- `yocto-workdir/sources/meta-ti/meta-ti-bsp/recipes-bsp/zephyr-fw/zephyr-openamp-rsc-table-fw.bb`:
  - Packages `zephyr_openamp_rsc_table.elf` for `am64xx` core `mcu-m4f0_0`.
  - Fetches precompiled artifacts from `glneo/zephyr-firmware` at `ef5aec48e589902839ebae7ad753c68cf498c15f`; recipe version is `3.6.0`.
  - Does not compile Zephyr. It installs the ELF under `/lib/firmware/zephyr/am64/mcu-m4f0_0/` and defines the firmware alias `am64-mcu-m4f0_0-fw`.
- `meta-ampliphy/recipes-images/images/phytec-headless-image.bb` includes `packagegroup-coprocessor`.
- For K3, `meta-ampliphy/recipes-images/packagegroups/packagegroup-coprocessor.bb` depends on `mcu-plus-sdk-firmware`.
- `meta-ampliphy/recipes-examples/phytec-mcu-plus-sdk-firmware_git/mcu-plus-sdk-firmware_git.bb` directly installs its AM64 M4F firmware to `/lib/firmware/am64-mcu-m4f0_0-fw`.
- Therefore, adding the Zephyr firmware package to the default image without changing package selection/ownership risks a collision on `/lib/firmware/am64-mcu-m4f0_0-fw`. Decide explicitly how to replace or select the M4F firmware first.
- The TI layer also has `ti-rpmsg-char` recipes. In the checked-out `packagegroup-coprocessor.bb`, `ti-rpmsg-char-examples` is added for some SoCs, but not in the generic K3 dependency.

## Upstream example

- Zephyr sample: [OpenAMP using resource table](https://docs.zephyrproject.org/latest/samples/subsys/ipc/openamp_rsc_table/README.html).
- Current documented AM64 target: `sk_am64/am6442/m4`.
- Build from a Zephyr workspace with:

  ```sh
  west build -p -b sk_am64/am6442/m4 samples/subsys/ipc/openamp_rsc_table
  ```

- The output ELF is `zephyr_openamp_rsc_table.elf`.
- The example supports a Linux `rpmsg_client_sample` client and Linux `rpmsg_tty`; its Zephyr configuration also enables an RPMsg Shell backend.
- Linux needs the corresponding RPMsg client sample or TTY support. The Zephyr documentation warns that shared memory must be non-cacheable unless both processors perform the required cache maintenance.
- OpenAMP’s [TI board reference](https://openamp.readthedocs.io/en/latest/demos/system_reference-TI.html) documents this sample on TI SK-AM64B and PocketBeagle 2 with deploy firmware name `am64-mcu-m4f0_0-fw`. It does not list PHYTEC phyBOARD-Electra.

## Follow-up before deployment on phyBOARD-Electra

1. Confirm the exact board/SoC revision and that the M4F core, memory carveouts, resource table, and remoteproc configuration match the sample’s assumptions.
2. Resolve the firmware alias conflict in the test image, rather than installing both firmware providers unchanged.
3. On the board, identify the remoteproc instance by its `name` and device path; remoteproc numbering is not fixed.
4. Verify the selected firmware and Linux RPMsg support before starting the remote core. The Zephyr sample instructions require the remoteproc to be offline before loading/starting firmware.
5. Test on hardware before treating the prebuilt firmware or the upstream SK-AM64B build target as validated for PHYTEC.

## Source references

- Local Zephyr firmware recipe: `yocto-workdir/sources/meta-ti/meta-ti-bsp/recipes-bsp/zephyr-fw/zephyr-openamp-rsc-table-fw.bb`
- Local default image: `yocto-workdir/sources/meta-ampliphy/recipes-images/images/phytec-headless-image.bb`
- Local coprocessor package group: `yocto-workdir/sources/meta-ampliphy/recipes-images/packagegroups/packagegroup-coprocessor.bb`
- Local MCU+ firmware recipe: `yocto-workdir/sources/meta-ampliphy/recipes-examples/phytec-mcu-plus-sdk-firmware_git/mcu-plus-sdk-firmware_git.bb`
- Prebuilt firmware source at the recipe revision: [glneo/zephyr-firmware AM64 M4F directory](https://github.com/glneo/zephyr-firmware/tree/ef5aec48e589902839ebae7ad753c68cf498c15f/am64/mcu-m4f0_0)
