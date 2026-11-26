# Практическая работа №3

### По дисциплине: Основы ОС Linux

### Выполнила: Шкурай Ульяна Андреевна

### Преподаватель: Береснев Артем Дмитриевич

### Тема: Расширение скриптов на BASH: работа с оборудованием и модулями ядра

---

## Ход работы

### Часть 1. Стенд и подключение по паролю

Запустим команду `systemctl status ssh`, чтобы убедиться в том, что сервер SSH запущен(`<...> Active: active (running) <...>`). Создадим пользователя командой `adduser sua-1`. В файл /etc/ssh/sshd_config добавим строки `PermitRootLogin yes`, `MaxAuthTries 2` и `LoginGraceTime 30` - это разрешит подключение root по ssh, установит ограничение попыток входа до двух раз и установит время на вход в 30 секунд. Проверим изменения командой `sshd -T | grep -E 'permitrootlogin|maxauthtries|logingracetime'`:

```
logingracetime 30
maxauthtries 2
permitrootlogin yes
```

С помощью подобного запроса можно также убедиться, что ssh активен и слушает порт 22: `sshd -T | grep 'listenaddres'`.

Подключимся к ВМ с хоста командой `ssh -p 2221 root@127.0.0.1`(для рута).
Отпечаток ключа сервера: `SHA256:X69qNrxl/rZ61wr5+5/XdwP/YTcUQTIHAQ8e9S43i4Q`

Вывод команды `who` - авторизированные на данный момент пользователи:
```
root     sshd pts/0   2026-11-22 15:30 (10.0.2.2)
sua-1    sshd pts/1   2026-11-22 15:29 (10.0.2.2)
myuser   seat0        2026-11-22 14:58
myuser   tty1         2026-11-22 14:58
```

Вывод команды `ss -tnp` - активные TCP-соединения:
```
State   Recv-Q   Send-Q       Local Address:Port       Peer Address:Port    Process
ESTAB   0        0                10.0.2.15:22             10.0.2.2:58873    users:(("sshd-session",pid=1361,fd=7),("sshd-session",pid=1339,fd=7))
ESTAB   0        0                10.0.2.15:22             10.0.2.2:58858    users:(("sshd-session",pid=1321,fd=7),("sshd-session",pid=1299,fd=7))
```

Здесь `Local Address:Port` показывает порт ВМ, а `Peer Address:Port` - порт другой стороны подключения(основного компьютера).

Скопируем файл debianfile.txt с основного компьютера на гостевой:
```bash
scp -P 2221 test.txt sua-1@127.0.0.1:~
```

Скопируем файл windowsfile.txt с ВМ на хост:
```bash
scp -P 2221 sua-1@127.0.0.1:/home/sua-1/windowsfile.txt ./
```

**Важно!** Обе команды запускаются из терминала основнго компьютера, не подключенного к ВМ.

### Часть 2. Пользователи и группы

В соответствии с инструкциями создан и запущен скрипт, создавший пользователей u1-u5 и установивший для них пароли DerParol1/2/3/4/5 соответственно.

**script31.sh**
```bash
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
```

Далее командой `addgroup project` была создана группа project, а затем командами `adduser u1 project` и `adduser u2 project` добавлены в нее пользователи u1 и u2. Для пользователей u1 и u2 членство в грруппе project можно проверить командой `id u1 u2` - в выводе указаны все группы каждого из пользователей, а также uid и gid:
```
uid=1003(u1) gid=1003(u1) группы=1003(u1),1008(project)
uid=1004(u2) gid=1004(u2) группы=1004(u2),1008(project)
```

Найдем новых пользователей в файле /etc/passwd командой `getent passwd | grep -E "u1|u2|u3|u4|u5"`:
```
u1:x:1003:1003::/home/u1:/bin/sh
u2:x:1004:1004::/home/u2:/bin/sh
u3:x:1005:1005::/home/u3:/bin/sh
u4:x:1006:1006::/home/u4:/bin/sh
u5:x:1007:1007::/home/u5:/bin/sh
```

И то же самое сделаем с файлом /etc/group командой `getent group | grep -E "u1|u2|u3|u4|u5"`:
```
u1:x:1003:
u2:x:1004:
u3:x:1005:
u4:x:1006:
u5:x:1007:
project:x:1008:u1,u2,u3
for_sec2:x:1009:u4,u5
```

Информация о пользователе в passwd хранится в семи полях, разделенных двоеточиями. Разберемся, за что отвечает каждая, на примере с пользователем u1.

1. u1 - имя пользователя и логин
2. x - заглушка, в старых Unix здесь записывались хэши паролей
3. 1003 - UID пользователя
4. 1003 - GID основной группы пользователя
5. Дополнительные сведения о пользователе(у пользователя u1 - пустое поле)
6. /home/u1 - домашний каталог пользователя
7. /bin/bash - оболочка, которая запускается при авторизации пользователя
   
Посмотрим на хэши паролей пользователей u1 и u2 командой `getent shadow | grep -E "u1|u2"`:
```
u1:$y$j9T$9EFbz.PLy5f5FBV/qsf5i.$C1Bt.01Ss0RlJH2dIhS/FPlt9QjVDskR2/jjakPMnj9:20779:0:99999:7:::
u2:$y$j9T$yD2eYl.9.qc6pL6USwB0B1$NhQ9hHTNpzl5Zv1LRZnWnNEYN4ynMsmt.sN9qkb5Yk3:20779:0:99999:7:::
```

Авторизуемся с разных терминалов от лица u1, u3 и root(для изменения группы project). С помощью команды `id` убедимся: пользователь u1 состоит в группе project, а пользователь u3 - нет. 

От лица root добавим пользователя u3 в группу project командой `adduser u3 project`. Вывод команды `id` в терминале u3 не изменился - членство в группе не отображается.

После выхода из сессии и повторной авторицации от лица u3 можно заметить, что членство в группе появилось. Это происходит, потому что информация о группах пользователя считывается только в начале сессии(обновляется только при следующем запуске).

### Часть 3. Права на файлы и каталоги

Для созданного каталога /DATA сменим группу командой `chgrp project /DATA`, а затем изменим права доступа: `chmod g+rwx /DATA`(все возможные действия над /DATA доступны группе-владельцу project) и `chmod o=rx /DATA`(другие пользователи(не владелец и не члены группы-владельца) могут только читать файлы каталога /DATA).

Создадим каталог /DATA/sec1. Используя sticky bit дадим всем пользователям права записывать сюда файлы, но удалять и переименовывать позволим только их собственные командой `chmod 1777 /DATA/sec1`(единица в начале - sticky bit).

Создадим каталог /DATA/sec2. Создадим группу for_sec2 и добавим в нее пользователей u4 и u5, а затем сделаем группу for_sec2 группой-владельцем, а пользователя u1 - владельцем каталога /DATA/sec2 командами `chgrp for_sec2 /DATA/sec2` и `chown u1 /DATA/sec2`. Чтобы u1 мог читать, изменять и удалять файлы, u4 и u5(члены группы for_sec2) могли только читать их, а другие пользователи вообще не имели доступа к каталогу, вызовем команду `chmod 750 /DATA/sec2`.

Создадим каталог /DATA/sec3 и скопируем в него nano. Пусть права на запуск /DATA/sec3/nano будут у всех, а запускаться он будет от лица владельца файла - u1(`chown u1 /DATA/sec3/nano`). Для этого добавим к правам suid: `chmod 4555 /DATA/sec3/nano`(четверка в начале - suid).  Заметим: теперь любой пользователь может записать файл в /DATA/sec2, используя /DATA/sec3/nano, т.к. он запускается с правами своего владельца - u1, который также имеет доступ к /DATA/sec2. В /usr/bin suid также имеют passwd, chsh, newgrp, su, mount, gpasswd, sudo, chfn И umount.

Вывод данных о правах и владельцах файлов части 3:
```
drwxrwxr-x 5 root project 4096 ноя 24 20:06 /DATA
drwxrwxrwt 2 root root 4096 ноя 24 19:24 /DATA/sec1
drwxr-x--- 2 u1 for_sec2 4096 ноя 24 19:55 /DATA/sec2
drwxrwxr-x 2 root root 4096 ноя 24 19:45 /DATA/sec3
-rwsrwxrwx 1 u1 root 303960 ноя 24 19:45 /DATA/sec3/nano
```

### Часть 4. Аутентификация по ключам SSH

На основном компьютере создадим пару ключей командой `ssh-keygen -t ed25519`. Парольные ключи сохранились в папке `C:\Users\USER\.ssh`. Вручную создадим файл ~/.ssh/authorized_keys в домашнем каталоге пользователя myuser и настроим права доступа командами `chmod 700 ~/.ssh` и `chmod 600 ~/.ssh/authorized_keys`. Добавим в конфигурационный файл sshd строки `PubkeyAuthentication yes`, `AuthorizedKeysFile .ssh/authorized_keys` и `PasswordAuthentication no`, чтобы подключить авторизацию по ключу(поиск в файле .ssh/authorized_keys) и отключить авторизацию по паролю. Также отключим возможность авторизоваться как рут в строке `PermitRootLogin no`.

Ппробуем авторизироваться от лица root: Permission denied (publickey). То же самое сообщение мы увидим при попытке авторизоваться от лица u1: Permission denied (publickey). Однако вход от лица myuser возможен по публичному ключу. 

Скопируем файл script31.sh из домашнего каталога myuser в текущий каталог хоста командой `scp -P 2221 myuser@127.0.0.1:/home/myuser/script31.sh .` - система запросит passfrase публичного ключа и позволит скопировать файл на хост.

### Часть 5. su, sudo, процессы и фоновый запуск

Добавим профиль студента в группу sudo командой `adduser sua-1 sudo`. Обновим сессию и по выводу команд `sudo -l` и `sudo id` убедимся, что пользователь имеет права на что угодно: `(ALL : ALL) ALL`; и является суперпользователем: `uid=0(root) gid=0(root) группы=0(root)`.

Заметим, что при смене пользователя командой `su -` меняется не только профиль, но и окружение: пользователь попадает в свой домащний каталог. А авторизация через `su` без дефиса не меняет окружение - пользователь остается в том же месте, откуда была произведена авторизация.

Установим для u1 правило в /etc/sudoers.d/u1(открываем в специальном редакторе командой `visudo -f /etc/sudoers.d/u1`) такое, что u1 сможет изменять пароли любых пользователей, кроме пароля root:
```
u1 ALL=(root) /usr/bin/passwd [A-Za-z]*, !/usr/bin/passwd root
```

При попытке выполнить через sudo команду, которая не позволена пользователю, выводится сообщение о невозможности выполнения:
```
19:59:13root~$ su - u1
$ sudo passwd root
Извините, пользователю u1 не разрешено выполнять «/usr/bin/passwd root» как root на debian.
$ sudo ls /root
Извините, пользователю u1 не разрешено выполнять «/usr/bin/ls /root» как root на debian.
```

Исследуем процессы. Команда `ps -eo pid,ppid,user,stat,cmd` выводит id процесса, id процесса-родителя, имя пользователя, запустившего процесс, состояние процесса и название процесса(команду). Проанализируем активные процессы и построим цепочку "родитель - потомок" от процесса оболочки bash до корневого процесса PID 1:
```
   1       0 root     Ss   /sbin/init
   1284       1 root     Ss   sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups
   2309    1284 root     Ss   sshd-session: sua-1 [priv]
   2331    2309 sua-1    S    sshd-session: sua-1@pts/0
   2332    2331 sua-1    Ss   -bash    
```

Сравним цепочку, построенную вручную с цепочкой pstree -sp "$(echo $$)":
```
systemd(1)───sshd(1284)───sshd-session(2309)───sshd-session(2331)───bash(2332)───pstree(2500)
```

Зависимости процессов установлены правильно.

В соответствии с заданием написан скрипт:

**script32.sh**

В бесконечном цикле раз в 2 секунды  дописывает в файл ~/script32.log строку с текущим временем, своим PID и PPID.
```bash
while true; do
        sleep 2
        d=$(date "+%Y-%m-%d %H:%M:%S")
        echo "$d PID: $$ PPID: $PPID" >> ~/script32.log
done
```

Проведем эксперимент с SIGHUP. Откроем две сессии. В одной запустим скрипт в фоновом режиме и посмотрим на его процессы:
```
sua-1@debian:~$ ./script32.sh &
[1] 6846
sua-1@debian:~$ ps -eo pid,ppid,stat,user,cmd | grep 6846
   6846    6842 S    sua-1    -bash
   6870    6846 S    sua-1    sleep 2
   6872    6842 S+   sua-1    grep 6846
```

Закроем первый терминал и во втором проверим статус процесса:
```
sua-1@debian:~$ ps -eo pid,ppid,stat,user,cmd | grep 6846
   6902    5533 S+   sua-1    grep 6846
```

Как мы видим, процесс умер.

Сделаем то же самое, только с nohup:
```
sua-1@debian:~$ nohup ./script32.sh &
[1] 6933
sua-1@debian:~$ nohup: ввод игнорируется, вывод добавляется в 'nohup.out'
nohup ./script32ps -eo pid,ppid,stat,user,cmd | grep 6933
   6933    6929 S    sua-1    /bin/sh ./script32.sh
   6942    6933 S    sua-1    sleep 2
   6944    6929 S+   sua-1    grep 6933
```

Проверка из другого терминала после закрытия:
```
sua-1@debian:~$ ps -eo pid,ppid,stat,user,cmd | grep 6933
   6933       1 S    sua-1    /bin/sh ./script32.sh
   6975    6933 S    sua-1    sleep 2
   6977    5533 S+   sua-1    grep 6933
```

Из-за nohup сигнал SIGHUP после закрытия терминала игнорируется, и процесс продолжает жить, хотя родительский процесс(оболочка) убит. Процесс 6933 был усыновлен корневым процессом.

### Часть 6. Аудит безопасности в скрипте инвентаризации

Измененный скрипт:
```bash
#lab3

# Настройка переменных
p_dir="$(find / -type d -name PASSPORT 2>/dev/null)"
report_file="$p_dir/inventory.txt"
log_file="$p_dir/log/report.log"
tmp_dir="$p_dir/tmp"
report_ver="v3"

# Проверка: запуск от рута?
check_privileges() {
	if ! [ "$(id -u)" -eq 0 ];then
		if ! sudo -v >/dev/null 2>&1; then
			echo "Для запуска недостаточно прав."
			exit 1
		fi
	fi
}

# Проверка: есть ли нужная утилита?
check_tool() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "Утилита $1 не найдена. Установите пакет: sudo apt install $2"
        exit 1
    fi
}

# Оформление записи раздела в файл
write_section() {
	echo "	=== $1 ===	" >> "$report_file"
	if [ -s "$2" ];then
		cat "$2" >> "$report_file"
	else
		echo "(нет данных)" >> "$report_file"
	fi
}

# Регистрация запуска в log_file
log_run() {
	mkdir -p "$(dirname "$log_file")"
	echo -n "Скрипт $report_ver был запущен:" >> "$log_file"
	date >> "$log_file"
}

# Справка при -h
usage() {
    echo "Использование: $0 [-h] [путь_к_отчёту]"
    echo "Скрипт собирает отчёт о системе в формате $report_ver"
    echo "Требуются права root или sudo"
    exit 0
}

# Прерывание при ошибке
die() {
	echo "ОШИБКА $*" >&2
	exit 1
}

# Удаление временных файлов
cleanup() {
	if [ -d "$tmp_dir" ];then
		find "$tmp_dir" -name "*.tmp" -delete
	fi
}


# Тут начинаем работать

check_privileges

if [ "$1" = "-h" ];then
	usage
fi


mkdir -p PASSPORT
cd PASSPORT
mkdir -p log
mkdir -p tmp
cd tmp

#lab1
date > date.tmp
hostname > hostname.tmp
whoami > whoami.tmp
who > who.tmp
pwd > pwd.tmp
ls > ls.tmp

#lab2
uname -r > uname1.tmp
uname -m > uname2.tmp
echo "$(cat uname1.tmp) $(cat uname2.tmp)" >  uname.tmp
cat /etc/os-release | grep "PRETTY_NAME=" > osver.tmp
lscpu | grep "Model name" > mod.tmp
lscpu | grep "MHz" > fr.tmp
echo "$(cat mod.tmp) $(cat fr.tmp)" > mod_fr.tmp
lscpu | grep "^CPU(s):" > lcores.tmp
lscpu | grep -i cache > cache.tmp
sudo lsmem | grep "Total online" > phismem.tmp
sudo dmidecode -t baseboard | grep "Product Name" > mb.tmp
sudo dmidecode -t bios | grep "Version" > biosver.tmp
sudo dmidecode -t bios | grep "Release Date" > biosdate.tmp
echo "$(cat biosver.tmp) $(cat biosdate.tmp)" > bios.tmp
lspci > devs.tmp

#lab3
getent passwd | awk -F: '$3 >= 1000 || $1 == "root" {print $1}' > users_list.tmp
> users.tmp

# Собираем данные для каждого пользователя
while read -r u; do
    echo "--- $u ---" >> users.tmp
    echo "  UID: $(id -u "$u")" >> users.tmp
    echo "  Группы: $(id -nG "$u" 2>/dev/null)" >> users.tmp
    echo "  Смена пароля: $(sudo env LC_ALL=C chage -l "$u" 2>/dev/null | grep -i "Last password change" | sed 's/.*: *//')" >> users.tmp
    if command -v lastlog2 >/dev/null 2>&1; then
        echo "  Последний вход: $(lastlog2 -u "$u" 2>/dev/null | tail -n 1)" >> users.tmp
    else
        echo "  Последний вход: (lastlog2 не установлен)" >> users.tmp
    fi
done < users_list.tmp

sshgen() {
	if sudo sshd -T | grep "$1" >/dev/null ;then
		echo "$(sudo sshd -T | grep $1) - параметр задан в конфигурационном файле" >> sshd.tmp
	else
		echo "$(sudo sshd -T | grep $1)" >> sshd.tmp
	fi
}

sshgen "permitrootlogin"
sshgen "port"
sshgen "logingracetime"
sshgen "maxauthtries"
sshgen "passwordauthentication"
sshgen "pubkeyauthentication"

ps -eo pid,ppid,user,%mem,comm --sort=-%mem | head -n 6 > top_mem.tmp
sudo grep "^[^:]*::" /etc/shadow > suspicious.tmp
getent passwd | awk -F: '$3 == 0 && $1 != "root"' >> suspicious.tmp
find /usr/bin /usr/sbin -perm -4000 -type f 2>/dev/null > suid.tmp


echo "МОЙ ОТЧЕТ" > "$report_file"
echo "Отчёт сформирован: $(date)" >> "$report_file"
echo "Формат отчёта: $report_ver" >> "$report_file"
if [ "$(id -u)" -eq 0 ]; then
    echo "Скрипт запущен от: root" >> "$report_file"
else
    echo "Скрипт запущен от: $(whoami) (через sudo)" >> "$report_file"
fi
echo "" >> "$report_file"

#lab1
write_section "Дата формирования" date.tmp
write_section "Имя хоста" hostname.tmp
write_section "Имя пользователя, выполняющего скрипт" whoami.tmp
write_section "Активные пользователи" who.tmp
write_section "Текущий каталог" pwd.tmp
write_section "Список файлов в текущем каталоге" ls.tmp

#lab2
write_section "Название и версия ядра, разрядность системы" uname.tmp
write_section "Версия ОС" osver.tmp
write_section "Модель и частота процессора" mod_fr.tmp
write_section "Количество логических ядер" lcores.tmp
write_section "Размеры кэша процессора по уровням" cache.tmp
write_section "Объем физической памяти" phismem.tmp
write_section "Модель материнской платы" mb.tmp
write_section "Версия и дата выпуска BIOS" bios.tmp
write_section "Устройства, подключенные к шине PCI" devs.tmp

#lab3
write_section "Пользователи (UID >= 1000 и root)" users.tmp
write_section "Параметры sshd" sshd.tmp
write_section "Топ-5 процессов по потреблению памяти" top_mem.tmp
write_section "Подозрительные учетные записи" suspicious.tmp
write_section "Файлы с SUID в /usr/bin и /usr/sbin" suid.tmp


log_run
cleanup
```

Отчет:
```
ОЙ ОТЧЕТ
Отчёт сформирован: Чт 26 ноя 2026 01:19:07 MSK
Формат отчёта: v3
Скрипт запущен от: sua-1 (через sudo)

	=== Дата формирования ===	
Чт 26 ноя 2026 01:19:06 MSK
	=== Имя хоста ===	
debian
	=== Имя пользователя, выполняющего скрипт ===	
sua-1
	=== Активные пользователи ===	
sua-1    sshd pts/1   2026-11-25 23:11 (10.0.2.2)
sua-1    sshd pts/0   2026-11-25 21:38 (10.0.2.2)
root     seat0        2026-11-25 14:51
root     tty1         2026-11-25 14:51
	=== Текущий каталог ===	
/home/sua-1/PASSPORT/tmp
	=== Список файлов в текущем каталоге ===	
biosdate.tmp
bios.tmp
biosver.tmp
cache.tmp
date.tmp
devs.tmp
fr.tmp
hostname.tmp
lcores.tmp
ls.tmp
mb.tmp
mod_fr.tmp
mod.tmp
osver.tmp
phismem.tmp
pwd.tmp
uname1.tmp
uname2.tmp
uname.tmp
users_list.tmp
users.tmp
whoami.tmp
who.tmp
	=== Название и версия ядра, разрядность системы ===	
6.12.107+deb13-amd64 x86_64
	=== Версия ОС ===	
PRETTY_NAME="Debian GNU/Linux 13 (trixie)"
	=== Модель и частота процессора ===	
Model name:                              AMD Ryzen 7 PRO 4750U with Radeon Graphics 
	=== Количество логических ядер ===	
CPU(s):                                  2
	=== Размеры кэша процессора по уровням ===	
L1d cache:                               64 KiB (2 instances)
L1i cache:                               64 KiB (2 instances)
L2 cache:                                1 MiB (2 instances)
L3 cache:                                16 MiB (2 instances)
	=== Объем физической памяти ===	
Total online memory:                1G
	=== Модель материнской платы ===	
	Product Name: VirtualBox
	=== Версия и дата выпуска BIOS ===	
	Version: VirtualBox 	Release Date: 12/01/2006
	=== Устройства, подключенные к шине PCI ===	
00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC [Natoma] (rev 02)
00:01.0 ISA bridge: Intel Corporation 82371SB PIIX3 ISA [Natoma/Triton II]
00:01.1 IDE interface: Intel Corporation 82371AB/EB/MB PIIX4 IDE (rev 01)
00:02.0 VGA compatible controller: VMware SVGA II Adapter
00:03.0 Ethernet controller: Intel Corporation 82540EM Gigabit Ethernet Controller (rev 02)
00:04.0 System peripheral: InnoTek Systemberatung GmbH VirtualBox Guest Service
00:05.0 Multimedia audio controller: Intel Corporation 82801AA AC'97 Audio Controller (rev 01)
00:06.0 USB controller: Apple Inc. KeyLargo/Intrepid USB
00:07.0 Bridge: Intel Corporation 82371AB/EB/MB PIIX4 ACPI (rev 08)
00:0b.0 USB controller: Intel Corporation 82801FB/FBM/FR/FW/FRW (ICH6 Family) USB2 EHCI Controller
00:0d.0 SATA controller: Intel Corporation 82801HM/HEM (ICH8M/ICH8M-E) SATA Controller [AHCI mode] (rev 02)
	=== Пользователи (UID >= 1000 и root) ===	
--- root ---
  UID: 0
  Группы: root
  Смена пароля: Sep 17, 2026
  Последний вход: (lastlog2 не установлен)
--- nobody ---
  UID: 65534
  Группы: nogroup
  Смена пароля: Sep 17, 2026
  Последний вход: (lastlog2 не установлен)
--- newus ---
  UID: 1000
  Группы: newus cdrom floppy audio dip video plugdev users netdev bluetooth
  Смена пароля: Sep 17, 2026
  Последний вход: (lastlog2 не установлен)
--- myuser ---
  UID: 1001
  Группы: myuser sudo users
  Смена пароля: Nov 19, 2026
  Последний вход: (lastlog2 не установлен)
--- sua-1 ---
  UID: 1002
  Группы: sua-1 sudo users
  Смена пароля: Nov 22, 2026
  Последний вход: (lastlog2 не установлен)
--- u1 ---
  UID: 1003
  Группы: u1 project
  Смена пароля: Nov 22, 2026
  Последний вход: (lastlog2 не установлен)
--- u2 ---
  UID: 1004
  Группы: u2 project
  Смена пароля: Nov 25, 2026
  Последний вход: (lastlog2 не установлен)
--- u3 ---
  UID: 1005
  Группы: u3 project
  Смена пароля: Nov 22, 2026
  Последний вход: (lastlog2 не установлен)
--- u4 ---
  UID: 1006
  Группы: u4 for_sec2
  Смена пароля: Nov 22, 2026
  Последний вход: (lastlog2 не установлен)
--- u5 ---
  UID: 1007
  Группы: u5 for_sec2
  Смена пароля: Nov 22, 2026
  Последний вход: (lastlog2 не установлен)
	=== Параметры sshd ===	
permitrootlogin no - параметр задан в конфигурационном файле
port 22
gatewayports no - параметр задан в конфигурационном файле
logingracetime 30 - параметр задан в конфигурационном файле
maxauthtries 2 - параметр задан в конфигурационном файле
passwordauthentication no - параметр задан в конфигурационном файле
pubkeyauthentication yes - параметр задан в конфигурационном файле
	=== Топ-5 процессов по потреблению памяти ===	
    PID    PPID USER     %MEM COMMAND
    268       1 root      2.2 systemd-journal
      1       0 root      1.4 systemd
   5523    1284 root      1.2 sshd-session
   7185    1284 root      1.2 sshd-session
    929       1 root      1.2 systemd
	=== Подозрительные учетные записи ===	
(нет данных)
	=== Файлы с SUID в /usr/bin и /usr/sbin ===	
/usr/bin/passwd
/usr/bin/chsh
/usr/bin/newgrp
/usr/bin/su
/usr/bin/mount
/usr/bin/gpasswd
/usr/bin/sudo
/usr/bin/chfn
/usr/bin/umount
```

### Вопросы и задания

1. Зачем при создании SSH-ключа предлагается задать парольную фразу и от какой угрозы она защищает?

При создании парольной фразы аутентификация приобретает еще одну ступень. Даже если злоумышленник получит ключ, он не сможет войти в систему без passfrase.

2. Зачем при первом подключении по SSH клиент показывает отпечаток ключа сервера и просит подтвердить его? Что произойдёт, если отпечаток изменится?

Клиент запоминает отпечаток при первом подключении и при каждом новом входе сверяет его, чтобы убедиться, что вы подключились именно к вашему серверу, а не к поддельному, который перехватил трафик. Ессли отпечаток изменится, вход в систему не будет позволен.

3. Если у двух пользователей одинаковые пароли, можно ли понять это по /etc/shadow? Почему?

Понять, что пароли пользователей совпадают, по /etc/shadow нельзя. Перед хэшированием к паролю добавляется соль - она изменяет хэш и понять, что у пользователей одинаковые пароли, визуально становится невозможным.

4. Заполните таблицу: атрибут (r, w, x, suid, sgid, sticky bit), сокращённое название, значение для файла, значение для каталога. В таблице должно быть 6 строк.

| Атрибут | Сокращённое название | Значение для файла | Значение для каталога |
|---|---|:-:|:-:|
| r | Read (чтение) | Можно читать содержимое файла | Можно просматривать список файлов в каталоге (ls) |
| w | Write (запись) | Можно изменять содержимое файла | Можно создавать, удалять и переименовывать файлы в каталоге (требуется также x) |
| x | Execute (выполнение) | Можно запустить файл как программу или скрипт | Можно войти в каталог (cd) и обращаться к файлам внутри него |
| suid | Set User ID | Файл выполняется с правами владельца файла (а не того, кто его запустил) | - |
| sgid | Set Group ID | Файл выполняется с правами группы-владельца | Новые файлы в каталоге наследуют группу каталога, а не основную группу пользователя |
| sticky bit | Sticky bit | - | Удалять/переименовывать файлы может только владелец файла, владелец каталога или root |

5. Почему для удаления файла нужны права на каталог, а не на файл? Какие изменения вносит установка sticky bit на каталог?

Удаление файла из каталога фактически является удалением записи о нем в каталоге, поэтому для удаления нужны права именно на каталог. Sticky bit ограничивает действия пользователей, имеющих парва на каталог, таким образом, чтобы они могли изменять и удалять только свои файлы и подкаталоги внутри, а чужие - остаются неприкамаемыми.

6. Приведите команду setfacl, которая даёт конкретному пользователю все права на файл, не делая его владельцем и не добавляя в группы. Как решить с помощью ACL задание 3 из Части 3?

```bash
setfacl -m u:имя_пользователя:rwx имя_файла
``` 

С помощью ACL можно точечно выдавать права пользовтаелям. В задании 3 части 3 это можно было реализовать так:
```bash
setfacl -m u:u1:rwx /DATA/sec2
setfacl -m u:u4:r-x /DATA/sec2
setfacl -m u:u5:r-x /DATA/sec2
```

7. Чем различаются su, su - и sudo? Почему в Debian для повседневной работы рекомендуют sudo, а не пароль root?

- `su` - переавторизирует пользователя, не изменяя его окружение.
- `su -` - авторизация переносит пользовател в его домашний каталог
- `sudo` - действие выполняется от лица root, при этом пользователь не меняется.

Рекомендуется использовать sudo для повседневной работы, потому что для него можно настроить разные права для разных пользователей, а информация обо всех действиях записывается.

8. Удалось ли вам обойти ограничение sudo из Части 5, Блок А? Почему правила с подстановочными знаками в sudoers считаются опасными?

Обойти ограничения sudo в части 5 не удалось. Подстановочные знаки в правилах могут быть опасны, потому что могут включать в себя то, чего автор не предполагал, или вести себя непредсказуемо.

9.  Чем отличается SIGTERM от SIGKILL? Какой из них процесс может перехватить?
   
- SIGTERM - бережная остановка процесса. Может быть перехвачен, изменяемые файлы при этом не будут повреждены.
- SIGKILL - принудительная, моментальная остановка процесса. Не может быть перехвачена, при этом файлы моут быть повреждены.

10.  Что происходит с процессом, запущенным через &, при закрытии SSH-сессии, и почему nohup меняет это поведение? Почему у процесса с nohup PPID после этого стал другим?

При закрытии терминала без nohup процесс оболочки отключается, а все его дочерние процессы получают сигнал SIGHUP - "пользователь ушел, прекращаем работу". С nohup этот сигнал игнорируется. При этоп процессы-потомки оболочки(которая была закрыта при закрытии терминала) остаются сиротами, и из усыновляет корневой процесс - поэтому их PPID меняется.

11.  Что такое зомби-процесс? Можно ли его убить командой kill -9 и почему?

Зомби-процесс - это процесс, который уже завершил свою работу, но продолжает занимать место среди процессов, потому что его родительский процесс еще не считал его данные. Такой процесс не может умереть - он уже завершен. Он исчезнет только когда родительский процесс считает его данные либо будет убит.

12.  Чем отличается вывод sshd -T от строк, найденных в sshd_config через grep? Приведите пример параметра, у которого они различаются.
   
sshd -T выводит фактически исполняемые значения. По умолчанию далеко не все они записаны в sshd_config - большинство закомментированы. После настройки sshd_config мы измении параметр permitrootlogin - по умолчанию grep вывоедет из sshd_config не только нашу строку, но и закомментированный, неактивный вариант - permitrootlogin prohibit-password, а sshd -T выведет только permitrootlogin no.

13.  Какой риск возникает, если владельцем исполняемого файла будет root и на этот файл будет установлен suid?

Если в такой программе есть уязвимость, злоумышленник сможет воспользоваться ей и найти способ выполнить любое дейсствие от лица root.