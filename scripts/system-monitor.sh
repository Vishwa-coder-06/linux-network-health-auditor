#!/bin/bash
#System Health Monitoring Module
#Collects basic linux system info and resource usage
HOSTNAME=$(hostname)
OS_NAME=$(. /etc/os-release && echo "$PRETTY_NAME")
UPTIME=$(uptime)
RESOURCE=$(free -h)
DISK=$(df -h /)
MEMORY_USAGE=$(free -b | awk 'NR==2 {printf "%.0f",(1-$7/$2)*100}')
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
C_THRESHOLD=90
W_THRESHOLD=80
printf "%-20s : %s\n" "Hostname" "$HOSTNAME"
printf "%-20s : %s\n" "OS" "$OS_NAME"
printf "%-20s  %s\n" "Uptime: $UPTIME"
echo -e "Resource:\n $RESOURCE"
echo -e "Disk:\n$DISK"

if [ "${MEMORY_USAGE}" -ge "${C_THRESHOLD}" ];then 
	echo "CRITICAL:Memory usage at ${MEMORY_USAGE}%"
elif [ "${MEMORY_USAGE}" -ge "${W_THRESHOLD}" ]; then 
	echo "WARNING:Memory usage at ${MEMORY_USAGE}%"
else 
	echo "Memory usage at ${MEMORY_USAGE}%"
fi

if [ "${DISK_USAGE}" -ge "${C_THRESHOLD}" ]; then 
	echo "CRITICAL:Disk usage at ${DISK_USAGE}%"
elif [ "${DISK_USAGE}" -ge "${W_THRESHOLD}" ]; then 
	echo "WARNING:Disk usage at ${DISK_USAGE}%"
else 
	echo "Disk usage at ${DISK_USAGE}%"
fi

CPU_TOTAL_TIME=$(head -n 1 /proc/stat | awk '{print $2+$3+$4+$5+$6+$7+$8+$9+$10+$11}')
CPU_IDLE_TIME=$(head -n 1 /proc/stat | awk '{print $5+$6}')
CPU_USAGE=$(awk -v total="$CPU_TOTAL_TIME" -v idle="$CPU_IDLE_TIME" 'BEGIN {if(total>0) printf "%.0f",(total-idle)*100/total}')
if [ "${CPU_USAGE}" -ge "${C_THRESHOLD}" ]; then
	echo "CRITICAL:CPU usage at ${CPU_USAGE}%"
elif [ "${CPU_USAGE}" -ge "${W_THRESHOLD}" ]; then
	echo "WARNING:CPU usage at ${CPU_USAGE}%"
else 
	echo "CPU usage at ${CPU_USAGE}%"
fi

CPU_TOTAL_1=$(head -n 1 /proc/stat | awk '{print $2+$3+$4+$5+$6+$7+$8+$9+$10+$11}')
CPU_IDLE_1=$(head -n 1 /proc/stat | awk '{print $5+$6}')
sleep 1
CPU_TOTAL_2=$(head -n 1 /proc/stat | awk '{print $2+$3+$4+$5+$6+$7+$8+$9+$10+$11}')
CPU_IDLE_2=$(head -n 1 /proc/stat | awk '{print $5+$6}')

CURRTOT=$(("CPU_TOTAL_2-CPU_TOTAL_1"))
CURRIDLE=$(("CPU_IDLE_2-CPU_IDLE_1"))
CURR_USAGE=$(awk -v total="$CURRTOT" -v idle="$CURRIDLE" 'BEGIN {if(total>0) printf "%.0f", (total-idle)*100/total}')	

if [ "${CPU_USAGE}" -ge "${C_THRESHOLD}" ]; then
        echo "CRITICAL:Current CPU usage at ${CURR_USAGE}%"
elif [ "${CPU_USAGE}" -ge "${W_THRESHOLD}" ]; then
        echo "WARNING:Current CPU usage at ${CURR_USAGE}%"
else 
        echo "Current CPU usage at ${CURR_USAGE}%"
fi
