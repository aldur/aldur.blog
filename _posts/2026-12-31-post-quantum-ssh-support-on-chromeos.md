---
title: 'Latch: Post-quantum SSH support on ChromeOS'
excerpt: >
  An SSH agent extension for post-quantum YubiKey signatures.
tags: [ChromeOS]
redirect_from:
  - /latch
related:
  - _posts/2025-06-26-yubikey-agent.md
  - _micros/ssh-from-chromeos-terminal.md
  - _micros/broken-signatures.md
---

Right in time for the end of the year and [the NSA's joint follow-up on
post-quantum cryptography][0], this post announces [Latch][1]: an SSH agent for
ChromeOS that makes it possible to use YubiKeys for post-quantum hybrid
signatures.

## Background

Post-quantum cryptographic schemes require several updated components along
the tech stack. In the case of SSH, that means the server, the client, the
cryptographic material, and (in most cases) the SSH agent that lets the client
request cryptographic signatures.

We have talked about using [Chromebooks](/_tag_indexes/ChromeOS.md) and
[YubiKeys](./2025-06-26-yubikey-agent.md) as a trusted computing base. When
using SSH, we traditionally used the [Google Smart Card Connector][2] to
make the YubiKeys available to the SSH client, either ChromeOS' Terminal or the
[Secure Shell extension][3].

However, the built-in SSH agent does not currently support PQ SSH schemes. In
addition, it only reads YubiKeys' PIV slot 9a and ignores keys in other slots.

Latch is my answer to both problems: a Chrome extension that works with
ChromeOS' Terminal and the Secure Shell extension and provides them with a
PQ SSH agent. To use it, replace `--ssh-agent=gsc` in your SSH relay server
options with `--ssh-agent=emfmloecdlanifhnlagbceeegpgccngi` (the extension ID).

## Under the hood

The easiest way to get PQ signatures out of a YubiKey is through FiloSottile's
[`yubikey-agent`][4]. Its setup sensibly allows leaving old ECC keys untouched
(usually at PIV slot 9a) and generating new keys in empty retired PIV slots.
_Which_ keys it generates depends on the YubiKey firmware version: typically a
hybrid scheme where one half is backed by hardware and the other is stored
PIN-protected on the YubiKey and used by the agent to sign in software.

Latch builds on top of `yubikey-agent`: literally! It applies a tiny patch to
its entrypoint[^patch], compiles it to WASM, and then executes it within the
Chrome extension's context. The existing Google Smart Card Connector provides
the channel between the hardware and the SSH agent.

[^patch]: [The 17-line patch][6] ignores slots the user hasn't
      enabled in the extension and makes touch notifications play nicely with
      ChromeOS.

<p align="center" markdown="1">
<picture class="text-align-center" markdown="1">
  <img src="{% link images/latch.svg %}" alt="A diagram showing ChromeOS' Terminal and Secure Shell talking over the SSH agent protocol to yubikey-agent compiled to WASM inside the Latch extension, which talks over PC/SC to the Smart Card Connector and over USB to a YubiKey's PIV slots." class="centered inverted">
</picture>
<small>A look under the hood at how to enable PQ signatures in ChromeOS.</small>
</p>

I deliberately kept things as small as possible and leveraged
existing, battle-tested components. The result is in [this repository][5],
which includes the extension's source code and the WASM glue. I have also
experimented with formal verification of the internal relay states.

The trust model adds the Latch extension and the WASM build of `yubikey-agent`
on top of ChromeOS, the SSH client, and the Smart Card Connector.

## Take it for a spin

I have been using Latch for the past two weeks and I am pretty happy with it:
[OpenSSH 10.7][7], released a few days ago, added client/server support for the
`ssh-mldsa87-p384` hybrid scheme, which I now use for SSH authentication.

If you use ChromeOS' Terminal or the Secure Shell extension, take it for a spin
and let me know how it goes. Reach out through the contacts in the footer for
comments, suggestions, and bug reports. If you need to report a security issue,
I have also enabled private security advisories on the GitHub repository.

Happy New Year, y'all! 🎆

#### Footnotes

[0]: https://www.nsa.gov/Press-Room/Press-Releases-Statements/Press-Release-View/Article/4687735/usg-follow-up-joint-statement-on-post-quantum-cryptography/
[1]: https://chromewebstore.google.com/detail/latch-%E2%80%94-ssh-agent-for-chr/emfmloecdlanifhnlagbceeegpgccngi
[2]: https://chromewebstore.google.com/detail/smart-card-connector/khpfeaanjngmcnplbdlpegiifgpfgdco
[3]: https://chromewebstore.google.com/detail/secure-shell/iodihamcpbpeioajjeobimgagajmlibd
[4]: https://github.com/FiloSottile/yubikey-agent
[5]: https://github.com/aldur/latch
[6]: https://github.com/aldur/latch/blob/6abe0db8af570d1400a195795c35d00aa743fc56/wasm/agent.patch
[7]: https://www.openssh.org/txt/release-10.7
