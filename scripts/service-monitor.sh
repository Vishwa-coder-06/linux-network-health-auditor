#!/bin/bash
SSH_STATUS=$(systemctl is-active ssh 2>/dev/null)
if [ "$SSH_STATUS" = "active" ]; then
   echo "SSH Service: RUNNING [PASS]"
else 
   echo "SSH Service: NOT RUNNING [$SSH_STATUS] [WARNING] "
fi

NGINX_STATUS=$(systemctl is-active nginx 2>/dev/null)
if [ "$NGINX_STATUS" = "active" ]; then
    echo "Nginx Service: RUNNING [PASS]"
elif [ "$NGINX_STATUS" = "inactive" ]; then
    echo "Nginx Service: STOPPED [WARNING]"
else
    echo "Nginx Service: NOT AVAILABLE [INFO]"
fi

check_port() {
	port=$1
	if ss -lntH | awk -v port=":$PORT" '$3 ~ (port "$") {found=1} END {exit !found}'; then
		echo "Port $PORT: LISTENING [PASS]"
	else 
		echo "Port $PORT: NOT LISTENING [INFO]"
	fi
}

check_port 22
check_port 80
check_port 443

