# pi-hole

Copy `.env.sample` to `.env` and set your private values (network subnet, gateway, static IP, host interface, nameserver). Then run `./pre.sh` to create the Docker network and generate `on_host/etc_resolv.conf`. Do not commit `.env` or the generated resolv file.

## netplan for clients

```yml
network:
  ethernets:
    ens160:
      dhcp4: true
      dhcp4-overrides:
        use-dns: false
      nameservers:
        addresses: [127.0.0.1]
  version: 2
```
