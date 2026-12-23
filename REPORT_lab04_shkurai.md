# Практическая работа №4

### По дисциплине: Основы ОС Linux

### Выполнила: Шкурай Ульяна Андреевна

### Преподаватель: Береснев Артем Дмитриевич

### Тема: Подсистема хранения Linux: диски, файловые системы, LVM

---

## Ход работы



### Часть 1. Подключение диска и монтирование файловой системы

После подключения диска к виртуальной машине выведем:

* Объем(и другую информацию) с помощью `lsblk`
```
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0    2G  0 disk 
sdb      8:16   0  7,7G  0 disk 
├─sdb1   8:17   0  6,9G  0 part /
├─sdb2   8:18   0    1K  0 part 
└─sdb5   8:21   0  810M  0 part [SWAP]
sr0     11:0    1 50,7M  1 rom  
```

* Размер одного сектора(физический) с помощью `/usr/sbin/blockdev --getss /dev/sda`
```
512
```

* Количество секторов с помощью `/usr/sbin/blockdev --getss /dev/sda`
```
4194304
```

После монтирования ФС и копирования файла выведем свободное место на всех смонтированных ФС с помощью `df -h`:
```
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
udev               463M            0  463M            0% /dev
tmpfs               97M         584K   97M            1% /run
/dev/sda1          6,8G         1,6G  4,8G           25% /
tmpfs              484M            0  484M            0% /dev/shm
tmpfs              5,0M            0  5,0M            0% /run/lock
tmpfs              1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs              484M            0  484M            0% /tmp
shared             156G         142G   14G           92% /media/sf_shared
tmpfs              1,0M            0  1,0M            0% /run/credentials/getty@tty1.service
tmpfs               97M          12K   97M            1% /run/user/1001
/dev/sdb1          974M         284K  906M            1% /mnt/disk1
```


### Часть 2. Получение информации и изменение параметров файловой системы

Корневая фйловая система находится на `/dev/sdb1`:
`/dev/sda1: UUID="230174c2-eb44-4939-ab5e-8a3f3a163aa6" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="ce2ddb82-01"`

Утилитой tune2fs -l для этого устройства определим: магическое число ФС; состояние ФС; число inode; число блоков; число блоков, зарезервированных для суперпользователя; число свободных блоков; число свободных inode; время последней записи; число монтирований с последней проверки:
```
Filesystem magic number:  0xEF53
Filesystem state:         clean
Inode count:              453376
Block count:              1810432
Reserved block count:     90521
Free blocks:              1352814
Free inodes:              391005
Last write time:          Sun Dec 20 15:43:01 2026
Mount count:              36
```

Утилитой df выведим информацию об inode и свободном месте для корневого раздела:
```
Файловая система Iнодов IИспользовано IСвободно IИспользовано% Cмонтировано в
/dev/sda1        453376         62374    391002            14% /
```

Исследуем изменение доли резервных блоков на разделе `/mnt/disk1`:
```
Файловая система disk1 до изменения доли резерва:
Block count:              262144
Reserved block count:     13107
Доля резерва - 5%

Файловая система disk1 после изменения доли резерва:
Block count:              262144
Reserved block count:     2621
Доля резерва - 1%
```

### Часть 3. Изменение размера раздела и файловой системы

Чтобы изменить размер раздела, нужно пересоздать его. при этом размер файловой системы не поменяется до того как мы не вывполним `resize`.
```
---ДО пересоздания раздела:
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0    2G  0 disk 
└─sdb1   8:17   0    1G  0 part

Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: E20048CF-D81B-47CD-A3BD-D5E2C349DE88

Device     Start     End Sectors Size Type
/dev/sdb1   2048 2099200 2097153   1G Linux filesystem

---ПОСЛЕ пересоздания раздела: 
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0    2G  0 disk 
└─sdb1   8:17   0    2G  0 part 

Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: E20048CF-D81B-47CD-A3BD-D5E2C349DE88

Device     Start     End Sectors Size Type
/dev/sdb1   2048 4192255 4190208   2G Linux filesystem

---ДО расширения ФС:
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/sdb1          974M         280K  906M            1% /mnt/disk1

---ПОСЛЕ расширения ФС:
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/sdb1          2,0G         280K  1,9G            1% /mnt/disk1
```

### Часть 4. Логические тома LVM

Были подключены семь дисков, для каждого был создан физический том. В соответствии с заданием шесть из них разбили на группы и смонтировали:
```
NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                           8:0    0  7,7G  0 disk 
├─sda1                        8:1    0  6,9G  0 part /
├─sda2                        8:2    0    1K  0 part 
└─sda5                        8:5    0  810M  0 part [SWAP]
sdb                           8:16   0    2G  0 disk 
└─sdb1                        8:17   0    2G  0 part 
sdc                           8:32   0    2G  0 disk 
└─sdc1                        8:33   0    2G  0 part 
  └─gr02-lv_stripe          254:1    0  400M  0 lvm  /mnt/vol2
sdd                           8:48   0    2G  0 disk 
└─sdd1                        8:49   0    2G  0 part 
  └─gr02-lv_stripe          254:1    0  400M  0 lvm  /mnt/vol2
sde                           8:64   0    2G  0 disk 
└─sde1                        8:65   0    2G  0 part 
  └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
sdf                           8:80   0    2G  0 disk 
└─sdf1                        8:81   0    2G  0 part 
  └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
sdg                           8:96   0    2G  0 disk 
└─sdg1                        8:97   0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdh                           8:112  0    2G  0 disk 
└─sdh1                        8:113  0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sr0                          11:0    1 50,7M  1 rom  


  VG   #PV #LV #SN Attr   VSize VFree   
  gr01   2   1   0 wz--n- 3,99g 1016,00m
  gr02   2   1   0 wz--n- 3,99g    3,60g
  gr03   2   1   0 wz--n- 3,99g    1,98g


  LV        VG   Attr       LSize   Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao----   3,00g                                                    
  lv_stripe gr02 -wi-ao---- 400,00m                                                    
  lv_mirror gr03 rwi-aor---   1,00g                                    100,00          


/dev/mapper/gr03-lv_mirror ext4       974M         280K  906M            1% /mnt/vol3
/dev/mapper/gr01-lv_linear ext4       2,9G         792K  2,8G            1% /mnt/vol1
/dev/mapper/gr02-lv_stripe ext4       365M         114K  341M            1% /mnt/vol2
```

Затем седьмой том добавили в группу `gr01`, а `lv_linear` расширили вместе с ФС.
```
NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                           8:0    0  7,7G  0 disk 
├─sda1                        8:1    0  6,9G  0 part /
├─sda2                        8:2    0    1K  0 part 
└─sda5                        8:5    0  810M  0 part [SWAP]
sdb                           8:16   0    2G  0 disk 
└─sdb1                        8:17   0    2G  0 part 
  └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
sdc                           8:32   0    2G  0 disk 
└─sdc1                        8:33   0    2G  0 part 
  └─gr02-lv_stripe          254:1    0  400M  0 lvm  /mnt/vol2
sdd                           8:48   0    2G  0 disk 
└─sdd1                        8:49   0    2G  0 part 
  └─gr02-lv_stripe          254:1    0  400M  0 lvm  /mnt/vol2
sde                           8:64   0    2G  0 disk 
└─sde1                        8:65   0    2G  0 part 
  └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
sdf                           8:80   0    2G  0 disk 
└─sdf1                        8:81   0    2G  0 part 
  └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
sdg                           8:96   0    2G  0 disk 
└─sdg1                        8:97   0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdh                           8:112  0    2G  0 disk 
└─sdh1                        8:113  0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sr0                          11:0    1 50,7M  1 rom  


  LV        VG   Attr       LSize   Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao----   4,00g                                                    
  lv_stripe gr02 -wi-ao---- 400,00m                                                    
  lv_mirror gr03 rwi-aor---   1,00g                                    100,00          


/dev/mapper/gr03-lv_mirror   974M         280K  906M            1% /mnt/vol3
/dev/mapper/gr01-lv_linear   3,9G         792K  3,7G            1% /mnt/vol1
/dev/mapper/gr02-lv_stripe   365M         114K  341M            1% /mnt/vol2
```

### Часть 5. Автоматическое монтирование

Чтобы тома монтировались автоматически при запуске системы нужно добавить в `/etc/fstab` строки:
```
/dev/gr01/lv_linear	/mnt/vol1	ext4	defaults,nofail	0	2
/dev/gr02/lv_stripe	/mnt/vol2	ext4	defaults,nofail	0	2
/dev/gr03/lv_mirror	/mnt/vol3	ext4	defaults,nofail	0	2
```

Проверим, работает ли теперь автомонтирование:
```
=== before rebooting ===
NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                           8:0    0  7,7G  0 disk 
├─sda1                        8:1    0  6,9G  0 part /
├─sda2                        8:2    0    1K  0 part 
└─sda5                        8:5    0  810M  0 part [SWAP]
sdb                           8:16   0    2G  0 disk 
└─sdb1                        8:17   0    2G  0 part 
  └─gr01-lv_linear          254:1    0    4G  0 lvm  /mnt/vol1
sdc                           8:32   0    2G  0 disk 
└─sdc1                        8:33   0    2G  0 part 
  └─gr01-lv_linear          254:1    0    4G  0 lvm  /mnt/vol1
sdd                           8:48   0    2G  0 disk 
└─sdd1                        8:49   0    2G  0 part 
  └─gr01-lv_linear          254:1    0    4G  0 lvm  /mnt/vol1
sde                           8:64   0    2G  0 disk 
└─sde1                        8:65   0    2G  0 part 
  └─gr02-lv_stripe          254:0    0  400M  0 lvm  /mnt/vol2
sdf                           8:80   0    2G  0 disk 
└─sdf1                        8:81   0    2G  0 part 
  └─gr02-lv_stripe          254:0    0  400M  0 lvm  /mnt/vol2
sdg                           8:96   0    2G  0 disk 
└─sdg1                        8:97   0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdh                           8:112  0    2G  0 disk 
└─sdh1                        8:113  0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sr0                          11:0    1 50,7M  1 rom  

=== after rebooting ===
NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                           8:0    0  7,7G  0 disk 
├─sda1                        8:1    0  6,9G  0 part /
├─sda2                        8:2    0    1K  0 part 
└─sda5                        8:5    0  810M  0 part [SWAP]
sdb                           8:16   0    2G  0 disk 
└─sdb1                        8:17   0    2G  0 part 
  └─gr01-lv_linear          254:1    0    4G  0 lvm  /mnt/vol1
sdc                           8:32   0    2G  0 disk 
└─sdc1                        8:33   0    2G  0 part 
  └─gr01-lv_linear          254:1    0    4G  0 lvm  /mnt/vol1
sdd                           8:48   0    2G  0 disk 
└─sdd1                        8:49   0    2G  0 part 
  └─gr01-lv_linear          254:1    0    4G  0 lvm  /mnt/vol1
sde                           8:64   0    2G  0 disk 
└─sde1                        8:65   0    2G  0 part 
  └─gr02-lv_stripe          254:0    0  400M  0 lvm  /mnt/vol2
sdf                           8:80   0    2G  0 disk 
└─sdf1                        8:81   0    2G  0 part 
  └─gr02-lv_stripe          254:0    0  400M  0 lvm  /mnt/vol2
sdg                           8:96   0    2G  0 disk 
└─sdg1                        8:97   0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdh                           8:112  0    2G  0 disk 
└─sdh1                        8:113  0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sr0                          11:0    1 50,7M  1 rom  

TARGET                                        SOURCE                     FSTYPE      OPTIONS
/                                             /dev/sda1                  ext4        rw,relatime,errors=remount-ro
├─/sys                                        sysfs                      sysfs       rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/security                      securityfs                 securityfs  rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/cgroup                            cgroup2                    cgroup2     rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursiveprot
│ ├─/sys/fs/pstore                            pstore                     pstore      rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/bpf                               bpf                        bpf         rw,nosuid,nodev,noexec,relatime,mode=700
│ ├─/sys/kernel/debug                         debugfs                    debugfs     rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/tracing                       tracefs                    tracefs     rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/fuse/connections                  fusectl                    fusectl     rw,nosuid,nodev,noexec,relatime
│ └─/sys/kernel/config                        configfs                   configfs    rw,nosuid,nodev,noexec,relatime
├─/proc                                       proc                       proc        rw,nosuid,nodev,noexec,relatime
│ └─/proc/sys/fs/binfmt_misc                  systemd-1                  autofs      rw,relatime,fd=41,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=1477
│   └─/proc/sys/fs/binfmt_misc                binfmt_misc                binfmt_misc rw,nosuid,nodev,noexec,relatime
├─/dev                                        udev                       devtmpfs    rw,nosuid,relatime,size=472160k,nr_inodes=118040,mode=755,inode64
│ ├─/dev/pts                                  devpts                     devpts      rw,nosuid,noexec,relatime,gid=5,mode=600,ptmxmode=000
│ ├─/dev/shm                                  tmpfs                      tmpfs       rw,nosuid,nodev,inode64
│ ├─/dev/mqueue                               mqueue                     mqueue      rw,nosuid,nodev,noexec,relatime
│ └─/dev/hugepages                            hugetlbfs                  hugetlbfs   rw,nosuid,nodev,relatime,pagesize=2M
├─/run                                        tmpfs                      tmpfs       rw,nosuid,nodev,noexec,relatime,size=99040k,mode=755,inode64
│ ├─/run/lock                                 tmpfs                      tmpfs       rw,nosuid,nodev,noexec,relatime,size=5120k,inode64
│ ├─/run/user/0                               tmpfs                      tmpfs       rw,nosuid,nodev,relatime,size=99036k,nr_inodes=24759,mode=700,inode64
│ ├─/run/credentials/systemd-journald.service tmpfs                      tmpfs       ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap
│ └─/run/credentials/getty@tty1.service       tmpfs                      tmpfs       ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap
├─/mnt/vol3                                   /dev/mapper/gr03-lv_mirror ext4        rw,relatime
├─/mnt/vol2                                   /dev/mapper/gr02-lv_stripe ext4        rw,relatime,stripe=128
├─/tmp                                        tmpfs                      tmpfs       rw,nosuid,nodev,nr_inodes=1048576,inode64
├─/mnt/vol1                                   /dev/mapper/gr01-lv_linear ext4        rw,relatime
└─/media/sf_shared                            shared                     vboxsf      rw,nodev,relatime,iocharset=utf8,uid=0,gid=989,dmode=0770,fmode=0770,tag=VBoxAutomounter

Файловая система           Размер Использовано  Дост Использовано% Cмонтировано в
udev                         462M            0  462M            0% /dev
tmpfs                         97M         704K   97M            1% /run
/dev/sda1                    6,8G         1,6G  4,8G           25% /
tmpfs                        484M            0  484M            0% /dev/shm
tmpfs                        5,0M            0  5,0M            0% /run/lock
tmpfs                        1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
/dev/mapper/gr03-lv_mirror   974M         280K  906M            1% /mnt/vol3
/dev/mapper/gr02-lv_stripe   365M         114K  341M            1% /mnt/vol2
tmpfs                        484M            0  484M            0% /tmp
/dev/mapper/gr01-lv_linear   3,9G         796K  3,7G            1% /mnt/vol1
tmpfs                        1,0M            0  1,0M            0% /run/credentials/getty@tty1.service
shared                       156G         137G   19G           89% /media/sf_shared
tmpfs                         97M          12K   97M            1% /run/user/0
```

Как мы видим, при перезапуске системы тома автоматически смонтированилсь в соответствующие точки, хотя до перезагрузки не были смонтированы.

### Отказоустойчивость и снапшоты

На зеркальном томе был создан файл `/mnt/vol3/test.txt`.

Команды сценария А:
```
journalctl -b | grep gr03
dmesg
pvs
vgs
lvs -a -o+devices

vgchange -ay --activationmode degraded gr03
mount /dev/gr03/lv_mirror /mnt/vol3
cat /mnt/vol3/test.txt

pvcreate /dev/sdi1
vgextend gr03 /dev/sdi1
lvconvert --repair gr03/lv_mirror
vgreduce --removemissing gr03

lvs -a -o name,copy_percent,devices
```

С помощью скрипта был создан динамический файл `/mnt/vol1/live.txt`:
```
while true; do
    date >> /mnt/vol1/live.txt
    sleep 3
done
```

Команды сценария Б:
```
lvcreate -s -L 1G -n snap1 gr01/lv_linear
mkdir -p /mnt/snap
mount -o ro /dev/gr01/snap1 /mnt/snap

wc -l /mnt/vol1/live.txt
wc -l /mnt/snap/live.txt
diff /mnt/vol1/live.txt /mnt/snap/live.txt

umount /mnt/snap
lvremove gr01/snap1
```

### Часть 7. Описание дисковой подсистемы в скрипте инвентаризации

Скрипт инвентаризации изменен, создан новый отчет. Оба файла припреплены к работе.