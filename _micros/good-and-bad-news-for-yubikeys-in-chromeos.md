---
title: 'Good and bad news for YubiKeys in ChromeOS'
date: 2026-12-19
tags: [ChromeOS]
---

If the crypto-apocalypse of the past couple weeks wasn't enough, I have (tiny)
good and bad news about YubiKeys in ChromeOS.

Bad news first: ChromeOS 158 breaks support for attaching YubiKeys on
Linux/Baguette. As far as I understand it, ChromeOS now claims an exclusive
lock on the USB device and `crosvm` cannot mount it. I opened an issue in [the
ChromeOS bug tracker][0].

Now for the good news: ChromeOS 161 (currently in `dev`) solves this by
allowing `crosvm` to lock and attach to the USB device. This means that FIDO2
works _within_ Baguette (e.g. for SSH keys), but that the YubiKey won't work as
a passkey in ChromeOS while attached. It gives Linux users more control at a
slight UX cost (because you'll need to detach the key from Linux to use it as a
passkey).

As ChromeOS 161 [^even_versions] reaches the stable channel, you can use the
[Smart Card Connector][1] to [SSH from the Terminal][2] into Baguette (as [we
talked about it](_micros/ssh-from-chromeos-terminal.md) last year).

[^even_versions]: Technically, we'll need to wait for 162 because only even
  versions make it to stable in ChromeOS. This will likely take a couple
  of months.

[0]: https://issuetracker.google.com/issues/596817952
[1]: https://chromewebstore.google.com/detail/smart-card-connector/khpfeaanjngmcnplbdlpegiifgpfgdco
[2]: https://chromium.googlesource.com/apps/libapps/+/HEAD/nassh/docs/hardware-keys.md
