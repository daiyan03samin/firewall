#!/usr/bin/env bash
# Load these commands in the VPS root shell:
# source /root/packetguardians-demo.sh

guest-dmz() {
  # Fetch the DMZ page from the Guest network.
  ip netns exec guest curl --max-time 5 http://192.168.20.2/
}

lan-dmz() {
  # Fetch the same DMZ page from the LAN network.
  ip netns exec lan curl --max-time 5 http://192.168.20.2/
}

lan-employee() {
  # Confirm the Employee Portal responds from within the LAN.
  ip netns exec lan curl --max-time 5 http://192.168.10.2:8080/
}

guest-employee() {
  # Try the same portal from Guest. Check Cockpit Logs for DPT=8080.
  ip netns exec guest curl --max-time 5 http://192.168.10.2:8080/
}

guest-lan() {
  # Send one ICMP echo request to the same LAN host.
  ip netns exec guest ping -c 1 -W 2 192.168.10.2
}

ids-test() {
  # Test the Emerging Threats User-Agent signature (SID 2071584).
  ip netns exec lan curl --max-time 5 \
    -A 'GoodMoodle-VCProbe/1.0' http://192.168.20.2/
}

ids-basic() {
  # Send dummy Basic Auth credentials over HTTP to test SID 2006380.
  ip netns exec lan curl --max-time 5 \
    --basic -u 'demo:sample-only' http://192.168.20.2/
}

ids-log() {
  # Terminal fallback for the two demo alerts. Check the timestamps.
  grep -E '\[1:(2071584|2006380):[0-9]+\]' /var/log/suricata/fast.log | tail -n 10
}