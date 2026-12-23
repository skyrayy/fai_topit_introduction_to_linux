
# lab3: Создание структуры
mkdir -p PASSPORT
cd PASSPORT
p_dir="$(pwd)" # Сохраняем абсолютный путь к PASSPORT

mkdir -p log
mkdir -p tmp
touch log/report.log
touch inventory.txt
cd tmp

# Настройка переменных
report_file="$p_dir/inventory.txt"
log_file="$p_dir/log/report.log"
tmp_dir="$p_dir/tmp"
report_ver="v4"

# Проверка: запуск от рута?
check_privileges() {
    if ! [ "$(id -u)" -eq 0 ]; then
        if ! sudo -v >/dev/null 2>&1; then
            echo "Для запуска недостаточно прав."
            exit 1
        fi
    fi
}

# Оформление записи раздела в файл
write_section() {
    echo "=== $1 ===" >> "$report_file"
    if [ -s "$2" ]; then
        cat "$2" >> "$report_file"
    else
        echo "(нет данных)" >> "$report_file"
    fi
}

# Регистрация запуска в log_file
log_run() {
    mkdir -p "$(dirname "$log_file")"
    echo -n "Скрипт $report_ver был запущен: " >> "$log_file"
    date >> "$log_file"
}

# Справка при -h
usage() {
    echo "Использование: $0 [-h] [путь_к_отчёту]"
    echo "Скрипт собирает отчёт о системе в формате $report_ver"
    echo "Требуются права root или sudo"
    exit 0
}

# Удаление временных файлов
cleanup() {
    if [ -d "$tmp_dir" ]; then
        find "$tmp_dir" -name "*.tmp" -delete
    fi
}

# --- Начало работы ---
check_privileges
if [ "$1" = "-h" ]; then
    usage
fi

# lab1
date > date.tmp
hostname > hostname.tmp
whoami > whoami.tmp
who > who.tmp
pwd > pwd.tmp
ls > ls.tmp

# lab2
uname -r > uname1.tmp
uname -m > uname2.tmp
echo "$(cat uname1.tmp) $(cat uname2.tmp)" > uname.tmp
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

# lab3
getent passwd | awk -F: '$3 >= 1000 || $1 == "root" {print $1}' > users_list.tmp
> users.tmp # Очищаем файл перед записью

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
    if sudo sshd -T | grep "$1" >/dev/null; then
        echo "$(sudo sshd -T | grep "$1") - параметр задан в конфигурационном файле" >> sshd.tmp
    else
        echo "$(sudo sshd -T | grep "$1")" >> sshd.tmp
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

# lab4
lsblk -dn -e7 -o NAME,SIZE,MODEL > disks.tmp
echo '' >> disks.tmp
while read -r disk _ _; do
    ss=$(sudo blockdev --getss /dev/$disk 2>/dev/null)
    sz=$(sudo blockdev --getsz /dev/$disk 2>/dev/null)
    echo "$disk: сектор=${ss:-?} байт, секторов=${sz:-?}" >> disks.tmp
done < <(lsblk -dn -e7 -o NAME)

lsblk -ln -o NAME,PKNAME,SIZE,TYPE > parts_raw.tmp
grep " part$" parts_raw.tmp > parts_list.tmp
> parts.tmp
while read -r name parent size type; do
    echo "$name (диск: $parent, размер: $size)" >> parts.tmp
done < parts_list.tmp
echo '' >> parts.tmp

lsblk -dn -e7 -o NAME | while read -r d; do
    pt=$(sudo blkid -o value -s PTTYPE /dev/$d 2>/dev/null)
    if [ -n "$pt" ]; then
        echo "$d: таблица разделов — $pt" >> parts.tmp
    fi
done
echo '' >> parts.tmp

lsblk -f -n -o NAME,FSTYPE,UUID,LABEL,SIZE > fs.tmp
echo "" >> fs.tmp
df -hT > df_all.tmp
tail -n +2 df_all.tmp >> fs.tmp

> mounts.tmp
while read -r dev _ _ _ _ _; do
    case "$dev" in
        \#*|"") continue ;;
    esac
    if ! findmnt -r -n "$dev" > /dev/null 2>&1; then
        echo "  $dev" >> mounts.tmp
    fi
done < /etc/fstab
echo '' >> mounts.tmp

if command -v pvs >/dev/null 2>&1 && sudo pvs 2>/dev/null | grep -q "/dev/"; then
    {
        echo "PV:"; sudo pvs -o pv_name,vg_name,pv_size,pv_free --noheadings --separator " | "
        echo "VG:"; sudo vgs -o vg_name,vg_size,vg_free --noheadings --separator " | "
        echo "LV:"; sudo lvs -o lv_name,vg_name,lv_size,lv_attr --noheadings --separator " | "
        echo "Отображение LV:"; sudo lvs -a -o+devices --noheadings
    } > lvm.tmp 2>/dev/null
else
    echo "LVM не используется" > lvm.tmp
fi

# Формирование заголовка отчета
echo "МОЙ ОТЧЕТ" > "$report_file"
echo "Отчёт сформирован: $(date)" >> "$report_file"
echo "Формат отчёта: $report_ver" >> "$report_file"
if [ "$(id -u)" -eq 0 ]; then
    echo "Скрипт запущен от: root" >> "$report_file"
else
    echo "Скрипт запущен от: $(whoami) (через sudo)" >> "$report_file"
fi
echo " " >> "$report_file"

# Запись секций
# lab1
write_section "Дата формирования" date.tmp
write_section "Имя хоста" hostname.tmp
write_section "Имя пользователя, выполняющего скрипт" whoami.tmp
write_section "Активные пользователи" who.tmp
write_section "Текущий каталог" pwd.tmp
write_section "Список файлов в текущем каталоге" ls.tmp

# lab2
write_section "Название и версия ядра, разрядность системы" uname.tmp
write_section "Версия ОС" osver.tmp
write_section "Модель и частота процессора" mod_fr.tmp
write_section "Количество логических ядер" lcores.tmp
write_section "Размеры кэша процессора по уровням" cache.tmp
write_section "Объем физической памяти" phismem.tmp
write_section "Модель материнской платы" mb.tmp
write_section "Версия и дата выпуска BIOS" bios.tmp
write_section "Устройства, подключенные к шине PCI" devs.tmp

# lab3
write_section "Пользователи (UID >= 1000 и root)" users.tmp
write_section "Параметры sshd" sshd.tmp
write_section "Топ-5 процессов по потреблению памяти" top_mem.tmp
write_section "Подозрительные учетные записи" suspicious.tmp
write_section "Файлы с SUID в /usr/bin и /usr/sbin" suid.tmp

# lab4
write_section "Физические диски" disks.tmp
write_section "Разделы" parts.tmp
write_section "Файловые системы" fs.tmp
write_section "Точки монтирования" mounts.tmp
write_section "LVM" lvm.tmp

log_run
cleanup