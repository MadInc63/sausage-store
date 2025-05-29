## Способ обнаружить в системе исходный код скрипта, который выполняется, но был удалён.

### 1. Определяем PID нашего запущенного процесса **script.sh**
   ``` console
   $ ps aux | grep script.sh
   root        3974  0.0  0.1  12240  4740 pts/1    S+   06:00   0:00 sudo bash script.sh
   root        3975  0.0  0.0   9624  3600 pts/1    S+   06:00   0:03 bash script.sh
   student    17957  0.0  0.0   9036   724 pts/2    S+   07:44   0:00 grep --color=auto script.sh
   ```

### 2. Анализируем список открытых файловых дескрипторов процесса **PID:3975** 
   ``` console
   $ sudo ls -l /proc/3975/fd
   total 0
   lrwx------ 1 root root 64 May 29 06:00 0 -> /dev/pts/1
   lrwx------ 1 root root 64 May 29 06:00 1 -> /dev/pts/1
   lrwx------ 1 root root 64 May 29 06:00 2 -> /dev/pts/1
   lr-x------ 1 root root 64 May 29 06:37 255 -> '/opt/script.sh (deleted)'
   ```

### 3. Просматриваем исходный код скрипта в дескрипторе FD:255
   ``` console
   $ sudo cat /proc/3975/fd/255
   while true; do
     date >> /opt/my.log
     sleep 1
   done
   ```
### 4. Сохраняем исходный код скрипта в файл
   ``` console
    $ sudo cat /proc/3974/fd/255 > /tmp/recovered_script.sh
   ```