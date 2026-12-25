# Linux udev Setup for VIA/WebHID Devices

**Back to:** [Main README](../README.md)

By default, Linux does not allow non-root applications (including browsers) to open raw HID devices such as keyboards. VIA’s web configurator uses the **WebHID API** in the browser, which still requires underlying access to `/dev/hidraw*` devices.

This guide shows how to grant your user permission to access your keyboard *without* root, using **udev rules**.

For a deeper dive into udev commands and syntax, see [`../shell-commands/02-commands/udevadm.md`](../shell-commands/02-commands/udevadm.md).

---

## Why This Is Necessary

When you connect your keyboard on Linux and open VIA in the browser (Chrome/Chromium), you may see errors like:

```
NotAllowedError: Failed to open the device
Received invalid protocol version from device
```

The first part is almost always due to missing udev permissions.
Browsers (Chrome/Chromium) rely on libhid and underlying OS permissions to talk to USB HID devices. Without proper rules, VIA cannot open the USB HID interface.

---

## Step-by-Step: Add udev Rule

Create a udev rule that gives your user access to hidraw devices for your specific keyboard.

1. **Open a terminal.**

2. Create a new udev rules file:

   ```bash
   sudo nano /etc/udev/rules.d/70-via.rules
   ```

   The number matters: `uaccess` only works if the tag is set before systemd's `73-seat-late.rules` runs, so the file must sort before `73` (a `99-*.rules` file has no effect). If you previously created `/etc/udev/rules.d/99-via.rules`, remove it:

   ```bash
   sudo rm /etc/udev/rules.d/99-via.rules
   ```

3. Add the following rule:

   ```text
   # Grant access to Lily58 (example) for VIA/WebHID
   SUBSYSTEM=="hidraw", ATTRS{idVendor}=="04d8", ATTRS{idProduct}=="eb2d", TAG+="uaccess"
   ```

   Replace the `idVendor` and `idProduct` values with your device’s USB IDs if they differ.

   **Explanation of fields:**

   * `SUBSYSTEM=="hidraw"`
     Matches hidraw devices (raw USB HID interfaces).
   * `ATTRS{idVendor}` / `ATTRS{idProduct}`
     Restricts the rule to your keyboard’s VID/PID.
   * `TAG+="uaccess"`
     Lets systemd-logind add an ACL granting the active local session user read/write access to the device.

   Avoid `MODE="0666"`: it makes the device world-writable for every user and process, which `uaccess` makes unnecessary.

---

## Reload and Activate the Rule

After saving the file, you must reload the udev rules and trigger them (or unplug/replug the device).

```bash
sudo udevadm control --reload-rules
sudo udevadm trigger
```

Unplug and re-plug your keyboard so the new rule takes effect.

---

## Verify Device Permissions

Run:

```bash
ls -l /dev/hidraw*
```

The `+` at the end of the permissions indicates an ACL is set:

```
crw-rw----+ 1 root root 241, 0 Mar 10 12:34 /dev/hidraw3
```

Confirm the ACL grants your user access:

```bash
getfacl /dev/hidraw3
```

```
# file: dev/hidraw3
# owner: root
# group: root
user::rw-
user:<you>:rw-
group::rw-
mask::rw-
other::---
```

Check that the device corresponding to your keyboard lists `user:<you>:rw-`.

---

## Browser Requirements

To use VIA with WebHID on Linux:

* Use a **Chromium-based browser** (Google Chrome, Chromium, Brave)
  * Firefox and Firefox-based browsers (such as Zen) do *not* support WebHID.
* Ensure the browser is not sandboxed in a way that blocks `hidraw` access (some Snap/Flatpak builds may be restricted).
* Open VIA at:
  [https://usevia.app/](https://usevia.app/)

When you click **“Authorize Device”**, the browser will prompt you to allow access to the keyboard.

---

## Common Pitfalls

* **Wrong udev file location, name, or extension**
  Must be in `/etc/udev/rules.d/`, end with `.rules`, and sort before `73-seat-late.rules` (e.g., `70-via.rules`) for `uaccess` to apply.
* **Vendor/Product IDs**
  Use `lsusb` to verify the correct IDs for your board.
* **Snap/Flatpak browsers**
  These can block low-level device access; prefer a native package.
* **Session vs tty**
  The `TAG+="uaccess"` lets the active desktop session own the device. Without it, you may still get permission denied.

---

## Quick Reference

1. Create rule:

   ```text
   /etc/udev/rules.d/70-via.rules
   ```

   Example content:

   ```text
   SUBSYSTEM=="hidraw", ATTRS{idVendor}=="04d8", ATTRS{idProduct}=="eb2d", TAG+="uaccess"
   ```

2. Reload and replug:

   ```bash
   sudo udevadm control --reload-rules
   sudo udevadm trigger
   ```

3. Verify: `getfacl /dev/hidrawN` should list `user:<you>:rw-`.

4. Launch a Chromium-based browser (Chrome/Chromium/Brave) and open VIA.
