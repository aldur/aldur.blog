---
title: 'WiFi power saving adds latency to ChromeOS'
date: 2027-01-02
tags: [ChromeOS]
---

I spent some time debugging some weird ping spikes on my Chromebook, against a
particular WiFi 7 router sitting right next to it:

```bash
crosh> ping 192.168.8.1
PING 192.168.8.1 (192.168.8.1) 56(84) bytes of data.
64 bytes from 192.168.8.1: icmp_seq=1 ttl=64 time=413 ms
64 bytes from 192.168.8.1: icmp_seq=2 ttl=64 time=1057 ms
64 bytes from 192.168.8.1: icmp_seq=3 ttl=64 time=39.3 ms
64 bytes from 192.168.8.1: icmp_seq=4 ttl=64 time=119 ms
64 bytes from 192.168.8.1: icmp_seq=5 ttl=64 time=485 ms
64 bytes from 192.168.8.1: icmp_seq=6 ttl=64 time=2.94 ms
64 bytes from 192.168.8.1: icmp_seq=7 ttl=64 time=146 ms
crosh>
```

After some trial and error, an LLM suggested disabling WiFi power management:

```bash
crosh> wifi_power_save disable
Power save: off

crosh> ping 192.168.8.1
PING 192.168.8.1 (192.168.8.1) 56(84) bytes of data.
64 bytes from 192.168.8.1: icmp_seq=1 ttl=64 time=3.24 ms
64 bytes from 192.168.8.1: icmp_seq=2 ttl=64 time=7.58 ms
64 bytes from 192.168.8.1: icmp_seq=3 ttl=64 time=7.40 ms
64 bytes from 192.168.8.1: icmp_seq=4 ttl=64 time=6.77 ms
64 bytes from 192.168.8.1: icmp_seq=5 ttl=64 time=6.25 ms
crosh>
```

Just like clockwork.

Unfortunately, that setting doesn't survive reboot:

```bash
crosh> wifi_power_save --help
wifi_power_save < status | enable | disable >  
  Enable or disable WiFi power save mode.  This command is not persistent across
  system restarts.

crosh>
```
