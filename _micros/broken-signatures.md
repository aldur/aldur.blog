---
title: 'Broken signatures'
date: 2026-12-23
tags: [ChromeOS]
---

While looking for workarounds for the current [YubiKey support bug in
Baguette](./good-and-bad-news-for-yubikeys-in-chromeos.md) I discovered that
the Google Smartcard backend (used in SSH from ChromeOS' Terminal) sometimes
produces invalid ECDSA signatures due to incorrect handling (splitting and
joining) of `r` and `s`.

I opened [an upstream bug][0] that the Google team fixed in record time and
will reach the stable channel next year.

[0]: https://issuetracker.google.com/issues/598678005
