#!/usr/bin/env bash
# source /root/packetguardians-demo.sh

guest-dmz() {
  # Request the DMZ website from Guest and display only the HTTP status.
  printf 'Guest (192.168.30.2) → DMZ web server (192.168.20.2:80)\n'
  ip netns exec guest curl -fsS -o /dev/null --max-time 5 \
    -w 'Website response: HTTP %{http_code}\n' http://192.168.20.2/
}

guest-lan() {
  # Send one ping from Guest. 
  printf 'Guest (192.168.30.2) → LAN client (192.168.10.2) | ICMP ping\n'
  ip netns exec guest ping -c 1 -W 2 192.168.10.2
}

fw-log() {
  # Show the latest Guest-to-LAN ping rejection from the last two minutes.
  printf 'Firewall log | Guest → LAN ping rejection\n'
  journalctl -k --since '2 minutes ago' --no-pager |
    grep -E 'filter_FWD_guest_REJECT: IN=guest-vps OUT=lan-vps.*SRC=192\.168\.30\.2 DST=192\.168\.10\.2 .*PROTO=ICMP' |
    tail -n 1
}

ids-test() {
  # Send a normal HTTP request from LAN with the Suricata test header.
  printf 'LAN (192.168.10.2) → DMZ web server (192.168.20.2:80) | IDS test\n'
  ip netns exec lan curl -fsS -o /dev/null --max-time 5 \
    -w 'Website response: HTTP %{http_code}\n' \
    -A 'GoodMoodle-VCProbe/1.0' http://192.168.20.2/
}

ids-log() {
  # Show the latest alert for the signature used in the test.
  printf 'Suricata log | Signature 2071584\n'
  grep -F '[1:2071584:1]' /var/log/suricata/fast.log | tail -n 1
}