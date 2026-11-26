
if [ $UID -ne 0 ] ; then
	echo 'no'
	exit 1
fi

if [ "$#" -ne 2 ] ; then
	echo 'incorrect command'
	exit 1
fi

for i in $(seq "$2" "$(($2+$1-1))") ; do
	if ! id "u$i" >/dev/null 2>/dev/null ; then
		useradd -m "u$i"
		echo "u$i:DerParol$i" | chpasswd
	fi
done
