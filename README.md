# Kobo Optimization Guide

This repository contains a pre-configured setup for Kobo devices, aimed at power users who want to unlock more potential of their e-reader. This setup includes **NickelMenu** (with Dark Mode and Cloud support), **Calibre-Web Automated (CWA)** integration, high-quality **NV-optimized fonts**, improved **Wiktionary dictionaries**, and **Tailscale VPN** support.

---

## 📦 What's in this Repo?

- **`KoboRoot.tgz`**: The NickelMenu installer — not included in this repo, download from [pgaskin.net/NickelMenu](https://pgaskin.net/NickelMenu/).
- **`Kobo eReader.conf`**: Pre-configured system file enabling Dropbox, Google Drive, and CWA API endpoints.
- **`config`**: The NickelMenu configuration file for Dark Mode, Cloud, Reboot, and Tailscale shortcuts.
- **`fonts/`**: A collection of NV-optimized fonts (Bookerly, Atkinson Hyperlegible, etc.).
- **`scripts/`**: Tailscale installation, library switching, and optional CWA download checks.
- **`dict/`**: High-quality Wiktionary-based dictionaries — not included in this repo, download from the [Reader-Dict Project](https://github.com/reader-dict/monolingual).

---

## 🛠 Features Included

### 🌑 Dark Mode
Toggle Dark Mode instantly via the NickelMenu button.

### ☁️ Cloud & Wireless Sync
Direct access to Dropbox and Google Drive, plus automated syncing with **Calibre-Web-Automated**. Books appear automatically when hitting "Sync".

### 📖 Enhanced Typography
This setup uses the **NV Font Collection**, which is specifically patched for Kobo firmware to allow advanced weight (thickness) adjustments and better kerning.

### 🔒 Tailscale VPN
Use NickelMenu to switch between your home network and Tailscale. Check the connection and test a book download directly on the Kobo. If Tailscale is already installed and authenticated, skip to [step 8](#8-switch-between-home-wi-fi-and-tailscale).

---

## 🚀 Installation Instructions

### 1. Initial Setup
* Ensure your Kobo is connected to your PC.
* Make sure your computer is set to **"Show hidden files and folders"** (to see the `.kobo` directory).

### 2. Install NickelMenu
1. Download `KoboRoot.tgz` from [pgaskin.net/NickelMenu](https://pgaskin.net/NickelMenu/).
2. Copy it into the `.kobo/` folder on your e-reader.
3. Eject the Kobo and unplug it. The device will restart and install NickelMenu.

### 3. System Configuration (Cloud & CWA)
1. Reconnect your Kobo to the PC.
2. Navigate to `.kobo/Kobo/` and open `Kobo eReader.conf`.
3. Copy the relevant settings from the `Kobo eReader.conf` in this repo into your device's file.
   * Make sure to set the `api_endpoint` under `[OneStoreServices]` to your own Calibre-Web URL:
     ```ini
     [OneStoreServices]
     api_endpoint=http://your-server-ip:8083/kobo/your-unique-key
     ```

### 4. Setup NickelMenu Shortcuts

> **Requires:** Step 2 (NickelMenu installed)

1. Navigate to `.adds/nm/` (create the `nm` folder if it doesn't exist).
2. Copy the `config` file from this repo into that folder.
3. This adds shortcuts for **Dark Mode**, **Dropbox**, **Google Drive**, and **Reboot**.
   * For remote sync, install Tailscale in **step 7** and configure the library shortcuts in **step 8**.

### 5. Install Custom Fonts
1. Go to the root of your Kobo storage.
2. Create a folder named `fonts` (lowercase).
3. Copy the subfolders from the `fonts/` directory in this repo into that folder.
   * *Recommended:* Use **KF_Readerly** (Bookerly) or **KF_Legible_Next** (Atkinson) for the best experience.

### 6. Install Dictionaries
1. Download the desired dictionary files from the [Reader-Dict Project](https://github.com/reader-dict/monolingual) (e.g. `dicthtml-en-en.zip`, `dicthtml-da-da.zip`).
2. Navigate to `.kobo/custom-dict/` on your Kobo (create the folder if it doesn't exist).
3. Copy the `.zip` files into that folder. Do **not** unzip them.
   * *Note:* Safari on macOS may auto-unzip files — check your download settings if this happens.

### 7. Install Tailscale

> **Requires:** Step 4 (NickelMenu config copied)

The Kobo and the computer hosting CWA must be on the same tailnet. Make sure CWA accepts connections on the server’s Tailscale address.

> **Already connected?** Skip to [step 8](#8-switch-between-home-wi-fi-and-tailscale). You can update the menu and scripts without reinstalling Tailscale or signing in again.

#### 7.1 Copy kobo-tailscale to the Kobo
1. Download or clone the [kobo-tailscale](https://github.com/videah/kobo-tailscale) repository.
2. Choose an installer built for your Kobo model and kernel. The example below uses `clara-bw`. For another model, use the matching folder and change the `cd` path in your copy of `scripts/run-tailscale-install.sh` to match. Do not install a Clara BW kernel module on a Libra 2.
3. Copy `scripts/run-tailscale-install.sh` and `scripts/run-tailscale-auth.sh` from **this repo** into `.adds/kobo-cwa/` on your Kobo.
4. Copy the installer folder to the root of the Kobo drive (for example, `/mnt/onboard/clara-bw`).

#### 7.2 Enable the install menu items
In `.adds/nm/config`, uncomment the three **Step 1** lines in the Tailscale section, then eject and unplug.

#### 7.3 Install
1. Make sure WiFi is connected on the Kobo.
2. Tap **Install Tailscale** — runs in the background.
3. Tap **Tailscale Log** to confirm it succeeded.

#### 7.4 Authenticate
1. Tap **Tailscale Auth** — runs in the background.
2. Wait a few seconds, then tap **Tailscale Log** to get the login URL.
3. Open the URL on another device to authorize the Kobo.
4. Tap **Tailscale Log** again to verify the connection succeeded.

#### 7.5 Enable the Tailscale shortcuts
Reconnect over USB and comment out the three **Step 1** menu items. Continue to [step 8](#8-switch-between-home-wi-fi-and-tailscale) for library switching. Sections 7.6–7.8 are optional.

#### 7.6 Disable Tailscale DNS

> **Requires:** Step 7.3 (Tailscale installed)

If DNS stops working after connecting, temporarily add this to `.adds/nm/config`, tap it once, then remove it:
```
menu_item:main:Tailscale Fix DNS:cmd_output:9999:tailscale set --accept-dns=false
```

#### 7.7 Uninstall Tailscale

> **Requires:** Step 7.3 (Tailscale installed)

In `.adds/nm/config`, uncomment the **Uninstall Tailscale** line, copy to the Kobo, tap it, then re-comment it.

#### 7.8 Use Tailscale IP for Calibre-Web-Automated

> **Requires:** Step 3 (CWA configured) and Step 7.4 (Tailscale authenticated)

Update `api_endpoint` in `.kobo/Kobo/Kobo eReader.conf` to your server's Tailscale IP:
```ini
[OneStoreServices]
api_endpoint=http://<tailscale-ip>:8083/kobo/your-unique-key
```

### 8. Switch between home Wi-Fi and Tailscale

Start with CWA configured in step 3 and Tailscale authenticated in step 7.4. Back up `.adds/nm/config` and `.kobo/Kobo/Kobo eReader.conf` before editing them. Keep your CWA key private.

#### 8.1 Install or upgrade the shortcuts

1. Connect the Kobo over USB. Copy [switch-api.sh](scripts/switch-api.sh) and [toggle-tailscale.sh](scripts/toggle-tailscale.sh) into `.adds/kobo-cwa/`. Create the folder if needed.
2. In `.adds/nm/config`, copy the **Reboot** and **Step 2** entries from [config](config), replacing any older versions. Uncomment the three **Step 2** entries. Remove old shortcuts that call `.adds/tailscale/tailscale.sh`.
3. Replace the two example URLs in the menu entries. Use the **server’s** IP addresses and the same CWA key for both.

   | Menu item | Example library URL |
   | --- | --- |
   | **Tailscale** | `http://your-tailscale-ip:8083/kobo/your-key` |
   | **Tailscale Down** | `http://your-local-ip:8083/kobo/your-key` |

4. Optionally install the download check below. Eject the Kobo, unplug it, and connect to Wi-Fi.

#### 8.2 Sync away from home

1. Tap **NickelMenu → Tailscale**. The connection runs in the background so the menu can close immediately.
2. Open **Tailscale Status** to read the latest attempt. Allow up to 45 seconds for the VPN to connect. Reopen the status if it still says **Connecting**.
3. If prompted, tap **NickelMenu → Reboot**. Reconnect to Wi-Fi and tap **Sync** or download a book.

At home, tap **Tailscale Down** to switch back to the local address. Use **Reboot** again if prompted. You can also keep using Tailscale at home.

A successful switch updates `api_endpoint` and the reading service and cover URLs that use the previous library address. If the VPN command fails, the scripts leave the library settings alone.

#### 8.3 Check a download (optional)

1. In a local copy of [test-cwa-network.sh](scripts/test-cwa-network.sh), set `BOOK_ID` to the numeric Calibre ID of a small book available as KEPUB, for example `BOOK_ID="42"`. Leave it blank to check library initialization only.
2. Copy the script into `.adds/kobo-cwa/`. Copy the **Test CWA Download** and **CWA Test Results** entries from [config](config) to `.adds/nm/config` if missing, then uncomment both.
3. After ejecting and connecting to Wi-Fi, tap **Test CWA Download**. The check also runs automatically after a successful **Tailscale** connection when the script is installed.
4. Open **CWA Test Results**. A full test checks the library address, downloads the book to temporary storage, verifies the ZIP signature, and deletes the temporary copy. It leaves the VPN state unchanged.

#### 8.4 Troubleshooting

| Symptom | What to check |
| --- | --- |
| Connection times out | Connect to Wi-Fi first, then retry **Tailscale**. Check **Tailscale Status** for the last attempt. |
| VPN is running but sync fails away from home | Confirm the **Tailscale** entry uses the CWA server’s Tailscale IP. Use **Reboot** if prompted to load the new settings. |
| Library initialization fails | Check the CWA key, port, and server address. The Kobo must be able to reach CWA over the selected network. |
| Library works but the test book fails | Confirm the book ID and KEPUB availability. Try another small book. |

For local development, run `sh tests/tailscale.sh` from the repository root. The tests use temporary settings and simulated network commands.

---

## 📜 Credits
- **NickelMenu:** [pgaskin.net](https://pgaskin.net/NickelMenu/)
- **NV Fonts:** [Nico Verbruggen](https://github.com/nicoverbruggen/ebook-fonts)
- **Dictionaries:** [Reader-Dict Project](https://github.com/reader-dict/monolingual)
- **Calibre-Web-Automated:** [crocodilestick/Calibre-Web-Automated](https://github.com/crocodilestick/Calibre-Web-Automated)
- **Tailscale on Kobo:** [videah/kobo-tailscale](https://github.com/videah/kobo-tailscale)

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

---
*Disclaimer: Modifying your Kobo is done at your own risk. Always keep a backup of your original `Kobo eReader.conf` file.*
