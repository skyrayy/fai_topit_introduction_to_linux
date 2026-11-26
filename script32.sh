while true; do
	sleep 2
	d=$(date "+%Y-%m-%d %H:%M:%S")
	echo "$d PID: $$ PPID: $PPID" >> ~/script32.log
done
