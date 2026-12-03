# content-blocker

Block websites system-wide on macOS: in every browser and every app, with no extensions, accounts or subscriptions.

It writes blocklists into `/etc/hosts`, which the system checks before any DNS lookup. A blocked domain resolves to `0.0.0.0`, so it never loads.

- **Always on:** malware, adware, tracking and spam domains, plus your own list
- **Optional categories:** `porn`, `gambling`, `fakenews`, `social`
- **Small GUI** built from native macOS dialogs, with no Xcode or dependencies
- **Easy to undo:** one command removes everything it added and leaves the rest of `/etc/hosts` untouched

Category lists come from [StevenBlack/hosts](https://github.com/StevenBlack/hosts), a maintained merge of the big community blocklists (URLhaus, AdAway and others). About 80k domains are always on, and about 157k with `porn` enabled.

## Install

```bash
git clone https://github.com/Z-F-x/content-blocker.git
cd content-blocker
./install.sh
```

`install.sh` needs no sudo. It copies the working files to `~/Library/Application Support/ContentBlocker/` and builds **Content Blocker.app** into `~/Applications`.

> **Why the copy?** macOS privacy protection (TCC) stops an app running with admin rights from reading `~/Documents`. Run from there, you'd get `Operation not permitted (126)`. The copy in Application Support avoids that.

## Use

### GUI

Open **Content Blocker** with Spotlight.

1. The first window shows what is blocked now.
2. **Change…** lets you pick categories (⌘-click to pick several) or **OFF**, then **Apply**.
3. **Edit My List** opens your own blocklist in TextEdit. Save it, then run **Change… → Apply** to load it.

Applying asks for your Mac password, because `/etc/hosts` is owned by root.

### Command line

```bash
cd ~/Library/Application\ Support/ContentBlocker
sudo ./block.sh                  # your list + malware/adware/spam
sudo ./block.sh porn gambling    # ...plus categories
sudo ./block.sh off              # remove everything it added
```

Re-running replaces the previous state. Nothing stacks.

## Your own blocklist

`blocklist.txt` has one domain per line, and `#` starts a comment:

```
# 4chan
4chan.org
boards.4chan.org
4cdn.org
i.4cdn.org
```

- Bare domains (`example.com`) get `www.example.com` added automatically.
- Each entry is blocked for both IPv4 and IPv6.
- **There are no wildcards.** The hosts file can't block `*.example.com`, so list each subdomain you see in use. Your browser's DevTools Network tab shows which ones a site loads.

The copy in the repo only seeds the first install. After that, edit through the app (or `~/Library/Application Support/ContentBlocker/blocklist.txt`). Re-running `install.sh` never overwrites your edits.

## How it works

```
/etc/hosts
├── your existing entries         ← never touched
├── # >>> content-blocker
│   # categories: porn            ← read by the GUI to show state
│   0.0.0.0 4chan.org             ← your list
│   :: 4chan.org
│   0.0.0.0 <~157k domains>       ← StevenBlack list for the chosen categories
└── # <<< content-blocker
```

- The block between the markers is replaced on every run. `off` deletes it.
- A one-time backup of your original file is kept at `/etc/hosts.bak`.
- The downloaded list is treated as untrusted. Only the domain names are kept, and they're always pointed at `0.0.0.0`, so a compromised list can block things but can never redirect you anywhere.
- If the download fails, `/etc/hosts` is left unchanged.
- The DNS cache is flushed after each change. Browsers keep their own cache for about a minute, so restart the browser if a blocked site still opens.

## Optional: filtering DNS (covers subdomains)

Free filtering DNS servers block a domain *and all its subdomains*. They pair well with this tool:

| Provider | Blocks | Servers |
|---|---|---|
| Quad9 | malware, phishing | `9.9.9.9` `149.112.112.112` |
| AdGuard Family | ads, trackers, malware, adult, forced safe search | `94.140.14.15` `94.140.15.16` |
| CleanBrowsing Adult | malware, adult | `185.228.168.10` `185.228.169.11` |

```bash
sudo networksetup -setdnsservers Wi-Fi 94.140.14.15 94.140.15.16   # on
sudo networksetup -setdnsservers Wi-Fi empty                       # off
```

Use `networksetup -listallnetworkservices` if you're on something other than `Wi-Fi`. If a browser has "Secure DNS" / DNS-over-HTTPS set to its own provider, it bypasses this. Set it to off or "use current provider". The hosts file still applies either way.

## Limits

- **This is self-control, not a lock.** Any admin can run `off` or edit `/etc/hosts`.
- It covers this Mac only.
- It doesn't stop Tor, proxies, VPN apps with their own resolver, or visiting a raw IP address.
- There's no wildcard blocking (see filtering DNS above).

## For children's devices

For kids, use what is built for it, on top of or instead of this tool:

- **Screen Time + Family Sharing** (Mac, iPhone, iPad): it needs the parent passcode to change, and it covers website limits, app limits and downtime.
- **Filtering DNS on the home router** (AdGuard Family, NextDNS): one setting covers every device on the Wi-Fi, including phones, consoles and friends' devices.
- **Don't give children admin accounts.** Without admin rights they can't undo this tool or Screen Time.

## Test

```bash
./test.sh
```

It runs `block.sh` against a temporary copy of a hosts file (it needs network access, not sudo). It checks that blocking works, that re-running switches categories without stacking, and that `off` restores the original exactly.

## Uninstall

```bash
sudo ~/Library/Application\ Support/ContentBlocker/block.sh off
rm -rf ~/Library/Application\ Support/ContentBlocker ~/Applications/Content\ Blocker.app
```

## Files

| File | Purpose |
|---|---|
| `block.sh` | Builds the block in `/etc/hosts` |
| `blocklist.txt` | Your own domains (the seed for the first install) |
| `gui.applescript` | Source of the GUI app |
| `install.sh` | Copies the files out of `~/Documents` and builds the app |
| `test.sh` | Self-test against a temporary hosts file |

## License

MIT, see [LICENSE](LICENSE). Blocklists from [StevenBlack/hosts](https://github.com/StevenBlack/hosts) (MIT).
