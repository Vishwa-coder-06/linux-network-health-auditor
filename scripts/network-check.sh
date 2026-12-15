#!/bin/bash
INTERFACE=$(ip route show default | awk '{for(i=1;i<=NF;i++) if($i=="dev") print $(i+1); exit}')
if [ -n "$INTERFACE" ]; then
    echo "Networking Interface: $INTERFACE [PASS]"
else 
    echo "Networking Interface: NOT FOUND [FAIL]"
fi

GATEWAY=$(ip route show default | awk '{for(i=1;i<=NF;i++) if($i=="via") print $(i+1); exit}')
if [ -n "$GATEWAY" ]; then
    echo "Networking Gateway: $GATEWAY [PASS]"
else 
    echo "Networking Gateway: NOT FOUND [FAIL]"
fi

if ping -c 2 -W 2 "$GATEWAY" > /dev/null 2>&1; then
    echo "Gateway Reachability: REACHABLE [PASS]"
else 
    echo "Gateway Reachability: UNREACHABLE [WARNING]"
fi

DNS_RESULT=$(getent hosts google.com)
if [ -n "$DNS_RESULT" ]; then
    echo "DNS Resoultion: SUCCESS [PASS]"
else 
    echo "DNS Resolution: FAILED [WARNING]"
fi

if curl -Is --connect-timeout 5 https://www.google.com > /dev/null 2>&1; then
    echo "Internet Connectivity: CONNECTED [PASS]"
else 
    echo "Internet Connectivity: UNAVALIABLE [WARNING]"
fi

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 5 https://www.google.com)

if [[ "$HTTP_STATUS" =~ ^2|3 ]]; then
    echo "HTTP Connectivity: SUCCESS ($HTTP_STATUS) [PASS]"
else 
    echo "HTTP Connectivity: FAILED ($HTTPS_STATUS) [WARNING]"
fi



