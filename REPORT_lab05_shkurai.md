# Практическая работа №5

### По дисциплине: Основы ОС Linux

### Выполнила: Шкурай Ульяна Андреевна

### Преподаватель: Береснев Артем Дмитриевич

### Тема: Основы контейнеризации в Linux: Docker

---

## Ход работы


### Часть 1. Установка и проверка Docker

Перед установкой Docker сделаем снимок ВМ и подключимся к ней по ssh с основного компьютера. В настройках NAT добавим проброс портов для сайта(8080 на 8080). После установки пакетов проверим `systemctl status docker`:
```text
● docker.service - Docker Application Container Engine
     Loaded: loaded (/usr/lib/systemd/system/docker.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-12-23 16:59:02 MSK; 3min 55s ago
 Invocation: ec2bcc6407714498ad8c43a051a0580a
TriggeredBy: ● docker.socket
       Docs: https://docs.docker.com
   Main PID: 7491 (dockerd)
      Tasks: 9
     Memory: 31.3M (peak: 33.3M)
        CPU: 1.228s
     CGroup: /system.slice/docker.service
             └─7491 /usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock

дек 23 16:59:00 debian dockerd[7491]: time="2026-12-23T16:59:00.808540175+03:00" level=info msg="Restoring containers: >
дек 23 16:59:00 debian dockerd[7491]: time="2026-12-23T16:59:00.916906574+03:00" level=info msg="Deleting nftables IPv4>
дек 23 16:59:00 debian dockerd[7491]: time="2026-12-23T16:59:00.937030245+03:00" level=info msg="Deleting nftables IPv6>
дек 23 16:59:01 debian dockerd[7491]: time="2026-12-23T16:59:01.857201245+03:00" level=info msg="Loading containers: do>
дек 23 16:59:01 debian dockerd[7491]: time="2026-12-23T16:59:01.877773383+03:00" level=info msg="Docker daemon" commit=>
дек 23 16:59:01 debian dockerd[7491]: time="2026-12-23T16:59:01.878018923+03:00" level=info msg="Initializing buildkit"
дек 23 16:59:02 debian dockerd[7491]: time="2026-12-23T16:59:02.011287386+03:00" level=info msg="Completed buildkit ini>
дек 23 16:59:02 debian dockerd[7491]: time="2026-12-23T16:59:02.025647451+03:00" level=info msg="Daemon has completed i>
дек 23 16:59:02 debian dockerd[7491]: time="2026-12-23T16:59:02.026028678+03:00" level=info msg="API listen on /run/doc>
дек 23 16:59:02 debian systemd[1]: Started docker.service - Docker Application Container Engine.
```


Подключим репозиторий Docker и установим пакеты. Запустим тестовый контейнер с помощью `docker run hello-world`:
```text
Unable to find image 'hello-world:latest' locally
latest: Pulling from library/hello-world
4f55086f7dd0: Pull complete
d5e71e642bf5: Download complete
Digest: sha256:8c1bdbe92e92a6c632bd8ece95b3547a40c7607df1e44fd91f649a030a4abdd1
Status: Downloaded newer image for hello-world:latest

Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/
```

#### Пояснение:

* На диске машины еще нет локального образа `hello-world` версии `latest`
* Демон Docker скачивает слои официального образа из репозитория `library/hello-world`
* Загрузка проверяется, образ сохраняется локально
* Демон создал и запустил контейнер

Выведем версии клиента и сервера с помощью `docker version`:
```text
Client: Docker Engine - Community
 Version:           29.10.2
 API version:       1.57
 Go version:        go1.27.5
 Git commit:        57d3ebd
 Built:             Thu Dec 10 20:26:19 2026
 OS/Arch:           linux/amd64
 Context:           default

Server: Docker Engine - Community
 Engine:
  Version:          29.10.2
  API version:      1.57 (minimum version 1.40)
  Go version:       go1.27.5
  Git commit:       d47b472
  Built:            Thu Dec 10 20:26:11 2026
  OS/Arch:          linux/amd64
  Experimental:     false
 containerd:
  Version:          v2.4.3
  GitCommit:        4c315d1b6e22360ebab31214e9e4302f503988df
 runc:
  Version:          1.5.3
  GitCommit:        v1.5.3-0-g46365c62
 docker-init:
  Version:          0.19.0
  GitCommit:        de40ad0
```

Сводная информация по вызову `docker system info`:

```text
Client: Docker Engine - Community
 Version:    29.10.2
 Context:    default
 Debug Mode: false
 Plugins:
  buildx: Docker Buildx (Docker Inc.)
    Version:  v0.39.1
    Path:     /usr/libexec/docker/cli-plugins/docker-buildx
  compose: Docker Compose (Docker Inc.)
    Version:  v5.8.1
    Path:     /usr/libexec/docker/cli-plugins/docker-compose

Server:
 Containers: 1
  Running: 0
  Paused: 0
  Stopped: 1
 Images: 1
 Server Version: 29.10.2
 Storage Driver: overlayfs
  driver-type: io.containerd.snapshotter.v1
 Logging Driver: json-file
 Cgroup Driver: systemd
 Cgroup Version: 2
 Plugins:
  Volume: local
  Network: bridge host ipvlan macvlan null overlay
  Log: awslogs fluentd gcplogs gelf journald json-file local splunk syslog
 CDI spec directories:
  /etc/cdi
  /var/run/cdi
 Swarm: inactive
 Runtimes: io.containerd.runc.v2 runc
 Default Runtime: runc
 Init Binary: docker-init
 containerd version: 4c315d1b6e22360ebab31214e9e4302f503988df
 runc version: v1.5.3-0-g46365c62
 init version: de40ad0
 Security Options:
  apparmor
   Profile: default
  seccomp
   Profile: builtin
  cgroupns
 Kernel Version: 6.12.107+deb13-amd64
 Operating System: Debian GNU/Linux 13 (trixie)
 OSType: linux
 Architecture: x86_64
 CPUs: 2
 Total Memory: 967.2MiB
 Name: debian
 ID: f9b1d3e3-9064-42ae-a5c3-ab8224ac1931
 Docker Root Dir: /var/lib/docker
 Debug Mode: false
 Experimental: false
 Insecure Registries:
  127.0.0.0/8
  ::1/128
 Live Restore Enabled: false
 Firewall Backend: iptables
  EnableUserlandProxy: true
  UserlandProxyPath: /usr/bin/docker-proxy
```

На момент проверки есть один образ и один остановленный контейнер.

### Часть 2. Первые контейнеры

Создадим контейнер с помощью `docker create --name web1 nginx`. Выведем список запущенных контейнеров и список всех контейнеров.

* `docker ps`
```
CONTAINER ID   IMAGE     COMMAND       CREATED          STATUS          PORTS     NAMES
733fd066438e   ubuntu    "/bin/bash"   30 seconds ago   Up 28 seconds             base
```

* `docker ps -a`
```
CONTAINER ID   IMAGE         COMMAND                  CREATED              STATUS                          PORTS     NAMES
722932ff5968   nginx         "/docker-entrypoint.…"   5 seconds ago        Created                                   web1
733fd066438e   ubuntu        "/bin/bash"              30 seconds ago       Up 28 seconds                             base
8484d48caa4d   hello-world   "/hello"                 About a minute ago   Exited (0) About a minute ago             lab5hello
```

После запуска и остановки контейнера:

* `docker start web1; docker ps`
```
web1
CONTAINER ID   IMAGE     COMMAND                  CREATED          STATUS          PORTS     NAMES
722932ff5968   nginx     "/docker-entrypoint.…"   7 seconds ago    Up 1 second     80/tcp    web1
733fd066438e   ubuntu    "/bin/bash"              32 seconds ago   Up 30 seconds             base
```

* `docker stop web1; docker ps -a`
```
web1
CONTAINER ID   IMAGE         COMMAND                  CREATED              STATUS                          PORTS     NAMES
722932ff5968   nginx         "/docker-entrypoint.…"   9 seconds ago        Exited (0) 1 second ago                   web1
733fd066438e   ubuntu        "/bin/bash"              34 seconds ago       Up 31 seconds                             base
8484d48caa4d   hello-world   "/hello"                 About a minute ago   Exited (0) About a minute ago             lab5hello
```

В отличие от `docker create`, команда `docker run` сразу запускает созданный контейнер. Запустим nginx в фоне, Ubuntu с оболочкой bash и одноразовый контейнер с удалением после выхода. Для web3 ограничим память и процессорное время:

```
docker run -d --name web2 nginx
docker run -it --name u1 ubuntu bash
exit
docker run --rm ubuntu echo "Hello, Docker!"
Hello, Docker!
docker run -d --name web3 --memory=256m --cpus=0.5 nginx
```

Выведем процессы контейнера и найдем главный процесс nginx на хосте:

```
docker top web2
Error response from daemon: runc did not terminate successfully: exit status 1: unable to get all container pids: lstat /sys/fs/cgroup/50b208a85b10700c096496b01502b381a718e29f79d2df090261b090d95fb7b1: no such file or directory

ps -ef | grep '[n]ginx'
nobody      2394    2368  0 13:57 ?        00:00:00 nginx: master process nginx -g daemon off;
nobody      2458    2394  0 13:57 ?        00:00:00 nginx: worker process
nobody      2459    2394  0 13:57 ?        00:00:00 nginx: worker process
nobody      2460    2394  0 13:57 ?        00:00:00 nginx: worker process

docker inspect -f '{{.State.Pid}}' web2
2394
grep NSpid /proc/2394/status
NSpid:  2394  1
pstree -sp 2394
tail(1)---containerd-shim(2368)---nginx(2394)-+-nginx(2458)
```

На стенде Docker работает без отдельных cgroups, поэтому `docker top` вернул ошибку. По полю NSpid видно, что PID главного процесса на хосте равен 2394, а внутри контейнера — 1. Процесс виден на хосте, т.к. у контейнера свое пространство имен PID, вложенное в пространство имен хоста.

Выведем статистику и фрагмент `docker inspect web3`:

* `docker stats --no-stream`
```
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O          BLOCK I/O         PIDS
72b9d79bacdc   web3      164.58%   1.416GiB / 8GiB     17.69%    558B / 126B      22.3MB / 9.27GB   139
50b208a85b10   web2      115.01%   1.415GiB / 8GiB     17.68%    866B / 126B      22.3MB / 9.27GB   139
733fd066438e   base      164.65%   1.416GiB / 8GiB     17.70%    36.2MB / 115kB   22.3MB / 9.27GB   139
```

* `docker inspect web3 | grep -E '"(Memory|NanoCpus|IPAddress)"'`
```
            "Memory": 268435456,
            "NanoCpus": 500000000,
                    "IPAddress": "172.17.0.4",
```

Для web3 заданы 256 МБ и 0,5 CPU. В `stats` виден общий лимит стенда 8 ГБ.

Перед очисткой проверим `hostname` и `docker ps -a`. Для проверки однострочника оставим только два новых контейнера test1 и test2. 
```bash
if IFS= read -rp "Введите I AM SURE: " answer && [ "$answer" = "I AM SURE" ]; then docker ps -aq | xargs -r docker rm -f; else echo CANCELED; fi
```

После каждого ввода выведем `docker ps -a`:

* Ввод: I AM SHURE
```
CANCELED
CONTAINER ID   IMAGE     COMMAND                  CREATED          STATUS          PORTS     NAMES
bed3ec96901b   nginx     "/docker-entrypoint.…"   10 seconds ago   Up 1 second     80/tcp    test2
3850548bcadf   nginx     "/docker-entrypoint.…"   18 seconds ago   Up 11 seconds   80/tcp    test1
```

* Ввод: I AM SURE
```
bed3ec96901b
3850548bcadf
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
```

* Ввод: I AM SURE
```
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
```

При пустом списке `xargs -r` не вызывает `docker rm`.

### Часть 3. Образ и контейнер: commit и Dockerfile

Установим nano в контейнере base.

Первые 20 строк вывода `docker diff base | head -n 20`:
```
C /usr
C /usr/bin
A /usr/bin/editor
A /usr/bin/pico
A /usr/bin/nano
A /usr/bin/rnano
C /usr/share
C /usr/share/doc
A /usr/share/doc/nano
A /usr/share/doc/nano/changelog.Debian.gz
A /usr/share/doc/nano/copyright
A /usr/share/doc/nano/examples
A /usr/share/nano
A /usr/share/nano/css.nanorc
A /usr/share/nano/javascript.nanorc
A /usr/share/nano/perl.nanorc
A /usr/share/nano/tcl.nanorc
A /usr/share/nano/texinfo.nanorc
A /usr/share/nano/yaml.nanorc
A /usr/share/nano/debian.nanorc
```

A — добавлен файл или каталог, C — изменен, D — удален. В списке есть `A /usr/bin/nano`.

Проверим наличие nano в исходном образе и в образе, созданном с помощью `commit`:

```
docker run --rm ubuntu which nano
echo $?
1
docker commit base my_ubuntu_nano
sha256:1126f8b710b73b866da7c7acda3eb790409f58fa2702ccb8e0df63106fcfaaa6
docker run --rm my_ubuntu_nano which nano
/usr/bin/nano
docker rm -f base
base
docker run --rm my_ubuntu_nano which nano
/usr/bin/nano
```

Исходный образ не изменился. После удаления base редактор остался в новом образе, т.к. изменения были сохранены в отдельном слое.

В пустом каталоге создадим файл [Dockerfile](Dockerfile):

```dockerfile
FROM ubuntu:24.04

RUN apt-get update && apt-get install -y nano iputils-ping && \
    rm -rf /var/lib/apt/lists/*

CMD ["/bin/bash"]
```

Соберем образ и проверим обе программы:

```
docker build -t my-ubuntu:1.0 .
docker run --rm my-ubuntu:1.0 bash -c 'nano --version | head -1; ping -c1 127.0.0.1'
 GNU nano, version 7.2
PING 127.0.0.1 (127.0.0.1) 56(84) bytes of data.
64 bytes from 127.0.0.1: icmp_seq=1 ttl=64 time=0.052 ms

--- 127.0.0.1 ping statistics ---
1 packets transmitted, 1 received, 0% packet loss, time 0ms
rtt min/avg/max/mdev = 0.052/0.052/0.052/0.000 ms
```

Сравним размеры образов и историю слоев до удаления my_ubuntu_nano:

* `docker images`
```
IMAGE                   ID             DISK USAGE   CONTENT SIZE   EXTRA
hello-world:latest      e2ac70e7319a       10.1kB             0B   U
my-ubuntu:1.0           049f29dbb81d       80.2MB             0B
my_ubuntu_nano:latest   1126f8b710b7        136MB             0B
nginx:latest            55a13bb4bd5f        164MB             0B   U
ubuntu:24.04            6226d003cc97       78.2MB             0B   U
ubuntu:latest           6226d003cc97       78.2MB             0B   U
```

* `docker image history my_ubuntu_nano`
```
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
1126f8b710b7   5 seconds ago   /bin/bash                                       57.9MB
6226d003cc97   8 days ago      /bin/sh -c #(nop)  CMD ["/bin/bash"]            0B
<missing>      8 days ago      /bin/sh -c #(nop) ADD file:386e8095830c34a79…   78.2MB
<missing>      8 days ago      /bin/sh -c #(nop)  LABEL org.opencontainers.…   0B
<missing>      8 days ago      /bin/sh -c #(nop)  ARG LAUNCHPAD_BUILD_ARCH     0B
<missing>      8 days ago      /bin/sh -c #(nop)  ARG RELEASE                  0B
```

* `docker image history my-ubuntu:1.0`
```
IMAGE          CREATED          CREATED BY                                      SIZE      COMMENT
049f29dbb81d   15 seconds ago   CMD ["/bin/bash"]                               0B        buildkit.dockerfile.v0
<missing>      15 seconds ago   RUN /bin/sh -c apt-get update && apt-get ins…   1.98MB    buildkit.dockerfile.v0
<missing>      8 days ago       /bin/sh -c #(nop)  CMD ["/bin/bash"]            0B
<missing>      8 days ago       /bin/sh -c #(nop) ADD file:386e8095830c34a79…   78.2MB
<missing>      8 days ago       /bin/sh -c #(nop)  LABEL org.opencontainers.…   0B
<missing>      8 days ago       /bin/sh -c #(nop)  ARG LAUNCHPAD_BUILD_ARCH     0B
<missing>      8 days ago       /bin/sh -c #(nop)  ARG RELEASE                  0B
```

Размер my_ubuntu_nano — 136 МБ. У верхнего слоя размер 57,9 МБ, в истории видна только оболочка bash. Размер my-ubuntu:1.0 — 80,2 МБ. В истории видна инструкция RUN, слой занимает 1,98 МБ, т.к. списки пакетов удалены при сборке. Удалим первый образ командой `docker rmi my_ubuntu_nano`.

### Часть 4. Данные и сеть

Создадим файл в каталоге хоста и подключим этот каталог к контейнеру. Второй файл создадим уже из контейнера:

```
mkdir -p /tmp/realdir
echo host > /tmp/realdir/host.txt
docker run -d --name d1 -v /tmp/realdir:/app ubuntu sleep infinity
docker exec d1 ls /app
host.txt
docker exec d1 sh -c 'echo container > /app/new.txt'
```

Скопируем файл в контейнер и обратно. После удаления d1 проверим содержимое обоих файлов на хосте:

```
docker cp /tmp/realdir/host.txt d1:/tmp/copy.txt
docker cp d1:/tmp/copy.txt /tmp/back.txt
docker rm -f d1
d1
cat /tmp/realdir/new.txt /tmp/back.txt
container
host
```

Создадим именованный том и подключим его сначала к d2, а после удаления d2 к новому контейнеру:

```
docker volume create my_data
my_data
docker run -d --name d2 -v my_data:/data ubuntu sleep infinity
docker exec d2 sh -c 'echo lab05 > /data/test.txt'
docker rm -f d2
d2
docker run --rm -v my_data:/data ubuntu cat /data/test.txt
lab05
docker volume ls
DRIVER    VOLUME NAME
local     my_data
docker volume inspect my_data
[
    {
        "CreatedAt": "2026-12-23T13:59:20+03:00",
        "Driver": "local",
        "Labels": null,
        "Mountpoint": "/home/dockerd/.local/share/docker/volumes/my_data/_data",
        "Name": "my_data",
        "Options": null,
        "Scope": "local"
    }
]
```

Файл сохранился. При bind mount путь на хосте задаем сами, для тома его выбирает Docker. Путь указан в Mountpoint.

Опубликуем порт 80 контейнера на порту 8080 ВМ:

```
docker run -d --name web -p 8080:80 nginx
curl -s http://localhost:8080 | head -5
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
<style>
ss -ltnp | grep :8080
LISTEN 0      0            0.0.0.0:8080      0.0.0.0:*
LISTEN 0      0                  *:8080            *:*
docker rm -f web
web
```

Создадим сеть и проверим доступность второго контейнера по имени:

```
docker network create my_network
docker run -dit --name u1 --network my_network my-ubuntu:1.0
docker run -dit --name u2 --network my_network my-ubuntu:1.0
docker exec u1 ping -c 2 u2
PING u2 (172.18.0.3) 56(84) bytes of data.
64 bytes from u2.my_network (172.18.0.3): icmp_seq=1 ttl=64 time=0.067 ms
64 bytes from u2.my_network (172.18.0.3): icmp_seq=2 ttl=64 time=0.136 ms

--- u2 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1003ms
rtt min/avg/max/mdev = 0.067/0.101/0.136/0.034 ms
docker network ls
NETWORK ID     NAME         DRIVER    SCOPE
4c74843014a7   bridge       bridge    local
c0316deb8f8d   host         host      local
01b55844de5b   my_network   bridge    local
852f6a0f9d67   none         null      local
26e60aeab574   wp_net       bridge    local
docker network inspect my_network | grep -E '"(Name|Subnet|IPv4Address|Driver)"'
        "Name": "my_network",
        "Driver": "bridge",
            "Driver": "default",
                    "Subnet": "172.18.0.0/16",
                "Name": "u1",
                "IPv4Address": "172.18.0.2/16",
                "Name": "u2",
                "IPv4Address": "172.18.0.3/16",
```

Встроенный DNS разрешил имя u2 в адрес 172.18.0.3. Получено 2 ответа из 2. В выводе видна также сеть wp_net, которую на стенде создали заранее для части 5.

```
docker rm -f u1 u2
docker network rm my_network
docker volume rm my_data
```

### Часть 5. Практика: WordPress и MySQL

#### Блок А. Запуск с параметрами в командной строке

Команды запуска:

```bash
docker run -d --name wp_db --network wp_net \
    -v /wp/db_data:/var/lib/mysql \
    -e MYSQL_ROOT_PASSWORD=Lab05Root \
    -e MYSQL_DATABASE=wordpress \
    -e MYSQL_USER=wp_user \
    -e MYSQL_PASSWORD=Lab05Pass \
    mysql:8.0

docker run -d --name wp_web --network wp_net \
    -p 8080:80 \
    -v /wp/wp_data:/var/www/html/wp-content \
    -e WORDPRESS_DB_HOST=wp_db \
    -e WORDPRESS_DB_NAME=wordpress \
    -e WORDPRESS_DB_USER=wp_user \
    -e WORDPRESS_DB_PASSWORD=Lab05Pass \
    wordpress:6.8-php8.3-apache
```

* `-d` — запуск в фоне.
* `--name` — имя контейнера. По имени wp_db сайт обращается к БД.
* `--network` — подключение обоих контейнеров к сети wp_net.
* `-v` — слева указан каталог хоста, справа — каталог контейнера. В db_data хранятся данные MySQL, в wp_data — содержимое wp-content, в том числе загруженные файлы.
* `-e` — передача переменной окружения. Для MySQL задаем пароль root, имя БД, пользователя и его пароль. Для WordPress указываем адрес БД и те же данные для входа под wp_user.
* `-p 8080:80` — публикация порта 80 контейнера на порту 8080 . Для БД порт не публикуем.

После запуска MySQL и WordPress проверим состояние контейнеров:

* `docker ps`
```
CONTAINER ID   IMAGE                             COMMAND                  CREATED          STATUS          PORTS                    NAMES
2bce614547e8   wordpress-lab:6.8-php8.3-apache   "docker-entrypoint.s…"   31 seconds ago   Up 7 seconds    127.0.0.1:8080->80/tcp   wp_web
26698936f993   mysql-lab:8.0                     "docker-entrypoint.s…"   45 seconds ago   Up 31 seconds   3306/tcp, 33060/tcp      wp_db
```

* `docker stats --no-stream`
```
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O           BLOCK I/O         PIDS
2bce614547e8   wp_web    3.32%     1.815GiB / 8GiB     22.69%    4.57kB / 3.92kB   22.9MB / 15.7GB   162
26698936f993   wp_db     2.67%     1.816GiB / 8GiB     22.69%    4.49kB / 3.58kB   22.9MB / 15.7GB   162
```

* `curl -I http://localhost:8080`
```
HTTP/1.1 302 Found
Date: Wed, 23 Dec 2026 11:01:54 GMT
Server: Apache/2.4.65 (Debian)
X-Powered-By: PHP/8.3.28
Expires: Wed, 11 Jan 1984 05:00:00 GMT
Cache-Control: no-cache, must-revalidate, max-age=0, no-store, private
X-Redirect-By: WordPress
Location: http://localhost:8080/wp-admin/install.php
Content-Type: text/html; charset=UTF-8
```

При первом обращении сайт перенаправил на страницу установки. На основном компьютере для этого откроем `http://127.0.0.1:8080`. На стенде первоначальная настройка выполнена через HTTP, запись «Практическая работа №5» опубликована с помощью функции WordPress `wp_insert_post`.

* `curl -I http://localhost:8080`
```
HTTP/1.1 200 OK
Date: Wed, 23 Dec 2026 11:01:58 GMT
Server: Apache/2.4.65 (Debian)
X-Powered-By: PHP/8.3.28
Link: <http://127.0.0.1:8080/index.php?rest_route=/>; rel="https://api.w.org/"
Content-Type: text/html; charset=UTF-8
curl -s http://127.0.0.1:8080 | grep -o 'Практическая работа №5' | head -1
Практическая работа №5
```

#### Блок Б. Пересоздание с ограничениями и файлами конфигурации

Сделаем снимок ВМ. Остановим и удалим контейнеры по именам, каталоги с данными оставим. Перенесем переменные в файлы. Пароли учебные.

Содержимое [db.env](db.env):

```
MYSQL_ROOT_PASSWORD=Lab05Root
MYSQL_DATABASE=wordpress
MYSQL_USER=wp_user
MYSQL_PASSWORD=Lab05Pass
```

Содержимое [wp.env](wp.env):

```
WORDPRESS_DB_HOST=wp_db
WORDPRESS_DB_NAME=wordpress
WORDPRESS_DB_USER=wp_user
WORDPRESS_DB_PASSWORD=Lab05Pass
```

Оставим права на чтение и запись только владельцу:

```
chmod 600 db.env wp.env
ls -l db.env wp.env
-rw------- 1 agent agent  99 Dec 23 13:56 db.env
-rw------- 1 agent agent 110 Dec 23 13:56 wp.env
```

Из каталога с файлами запустим контейнеры повторно:

```bash
docker run -d --name wp_db --network wp_net \
    -v /wp/db_data:/var/lib/mysql \
    --env-file db.env --memory=512m --cpus=0.5 mysql:8.0

docker run -d --name wp_web --network wp_net \
    -p 8080:80 -v /wp/wp_data:/var/www/html/wp-content \
    --env-file wp.env --memory=512m --cpus=0.5 wordpress:6.8-php8.3-apache
```

Проверим новые ID, ограничения в байтах и NanoCPUs, доступность сайта и наличие записи:

* `docker ps`
```
CONTAINER ID   IMAGE                             COMMAND                  CREATED              STATUS          PORTS                    NAMES
6c6970774612   wordpress-lab:6.8-php8.3-apache   "docker-entrypoint.s…"   35 seconds ago       Up 12 seconds   127.0.0.1:8080->80/tcp   wp_web
0818c772f979   mysql-lab:8.0                     "docker-entrypoint.s…"   About a minute ago   Up 35 seconds   3306/tcp, 33060/tcp      wp_db
```

* `curl -I http://localhost:8080`
* ```
HTTP/1.1 200 OK
Date: Wed, 23 Dec 2026 11:03:21 GMT
Server: Apache/2.4.65 (Debian)
X-Powered-By: PHP/8.3.28
Link: <http://127.0.0.1:8080/index.php?rest_route=/>; rel="https://api.w.org/"
Content-Type: text/html; charset=UTF-8
curl -s http://127.0.0.1:8080 | grep -o 'Практическая работа №5' | head -1
Практическая работа №5
```

ID контейнеров изменились. Сайт открылся без повторной установки, заголовок записи сохранился.

### Часть 6. Раздел «Docker» в скрипте инвентаризации

В `script_passport_v5.sh` добавлен раздел Docker.

На стенде для первой проверки исключили docker из PATH. Ответы `systemctl is-active` и проверку sudo имитировали в тестовой оболочке, команды выполнялись без повышения прав. Данные работающего Docker получены от демона. Часть системных сведений недоступна без прав root.

* До установки Docker
```
=== Docker ===
Docker не установлен
```

* При запущенных контейнерах
```
=== Docker ===
Клиент: 29.9.2  Сервер: 29.9.2
Образы (репозиторий, тег, ID, размер):
wordpress-lab	6.8-php8.3-apache	5ac6dcc3f990	726MB
mysql-lab	8.0	640a1f204d2c	770MB
my-ubuntu	1.0	049f29dbb81d	80.2MB
nginx	latest	55a13bb4bd5f	164MB
ubuntu	24.04	6226d003cc97	78.2MB
ubuntu	latest	6226d003cc97	78.2MB
hello-world	latest	e2ac70e7319a	10.1kB
Контейнеры (ID, имя, образ, статус, порты):
6c6970774612	wp_web	wordpress-lab:6.8-php8.3-apache	Up 16 seconds	127.0.0.1:8080->80/tcp
0818c772f979	wp_db	mysql-lab:8.0	Up 39 seconds	3306/tcp, 33060/tcp
```

* При остановленной службе
```
=== Docker ===
Docker установлен, служба не запущена
```

---

## Ответы на вопросы и задания

1. **Чем контейнер отличается от ВМ?** 

У ВМ есть свое ядро и виртуальное оборудование. Процессы контейнера используют ядро хоста. Пространства имен изолируют процессы, сеть и точки монтирования, cgroups учитывают и ограничивают ресурсы.

2. **Чем образ отличается от контейнера?** 

Образ состоит из слоев только для чтения. При создании контейнера добавляется изменяемый слой. В него установился nano, поэтому в новом контейнере из ubuntu редактора нет. При удалении контейнера этот слой удаляется. Данные в подключенных каталогах и именованных томах остаются.

3. **Что делают commit и diff?** 

`docker diff` показывает добавленные, измененные и удаленные файлы и каталоги. `docker commit` сохраняет изменения файловой системы контейнера в новом слое образа. Содержимое подключенных томов и каталогов, память и работающие процессы в него не попадают.

4. **Какие недостатки есть у commit?** 

По истории сложно восстановить команды, повторить сборку с нуля и проверить, какие лишние файлы сохранились. В образ могут попасть пароли и кеши пакетов. Commit удобен, если нужно временно сохранить состояние файлов при поиске ошибки.

5. **Была ли БД доступна извне?** 

Нет. Для wp_db порт 3306 на ВМ не публиковался. WordPress подключался к wp_db по внутренней сети wp_net.

6. **Почему сохранился сайт?** 

Файлы БД остались в `/wp/db_data`, содержимое wp-content — в `/wp/wp_data`. При повторном запуске подключили те же каталоги, указали те же параметры БД и снова опубликовали порт 8080. Текст записи хранится в БД.

7. **Как настроить автозапуск без docker-compose?** 

Включить запуск Docker командой `systemctl enable docker` и задать политику перезапуска, например `docker update --restart unless-stopped wp_db wp_web`. Остановленные вручную контейнеры при этом останутся остановленными.

8. **Как выбрать версию образа?** 

Указать тег, например `docker pull ubuntu:24.04`. Тег latest может со временем указывать на другую версию.

9. **Как посмотреть строку запуска?** 

На хосте — `ps -ww -p 2394 -o args=`, для процессов контейнера — `docker top web2 -eo pid,args`. У текущего процесса номер PID нужно взять из `docker inspect -f '{{.State.Pid}}' web2`.

10. **Чем удобен env-файл?** 

Параметры можно использовать повторно, пароли не нужно вводить в командной строке. Права 600 ограничивают доступ к файлу. Переменные остаются доступны через `docker inspect` пользователю с правами на управление Docker.

11. **Чем опасно массовое удаление?** 

`docker rm -f $(docker ps -aq)` удалит и запущенные, и остановленные контейнеры, в том числе чужие. Изменения в их записываемых слоях потеряются. Подтверждение защищает от случайного запуска. Данные bind mount останутся на хосте.

12. **Как скрипт проверяет Docker?** 

Функция `check_tool` ищет команду docker с помощью `command -v`. Если команда есть, проверяется `systemctl is-active --quiet docker`. При остановленной службе в отчет записывается «Docker установлен, служба не запущена». Запросы к демону в этом случае не выполняются.
