# docker/1c/Dockerfile
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV SRV1CV8_DATA=/var/lib/1c/v8.3
ENV SRV1CV8_PORT=1540
ENV SRV1CV8_REGPORT=1545
ENV SRV1CV8_RANGE=1560-1570
ENV SRV1CV8_SECLEV=0
ENV SRV1CV8_PINGPERIOD=10
ENV SRV1CV8_PINGTIMEOUT=30

# Зависимости (включая python для health HTTP)
RUN apt-get update && apt-get install -y --no-install-recommends \
    wget curl gnupg libgtk2.0-0 libglib2.0-0 \
    libfontconfig1 libxcomposite1 libxslt1.1 libxrender1 libxrandr2 \
    libasound2 locales supervisor netcat-openbsd python3 python3-pip ca-certificates \
 && locale-gen ru_RU.UTF-8 \
 && pip3 install flask \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y locales && \
    locale-gen ru_RU.UTF-8 && \
    update-locale LANG=ru_RU.UTF-8
ENV LANG=ru_RU.UTF-8
ENV LANGUAGE=ru_RU:ru
ENV LC_ALL=ru_RU.UTF-8
# Копируем установщик 1С (поместите *.run в docker/1c/installer/)
COPY installer/ /tmp/installer/

# Делать исполняемыми и запускать unattended установку
# (команда - пример — точные ключи зависят от вашего инсталлятора)
RUN chmod +x /tmp/installer/*.run && \
      /tmp/installer/*.run --mode unattended --enable-components server,client_full,ws,server_admin,ru

# Создаём символьную ссылку current -> последняя версия
RUN if [ -d "/opt/1cv8/x86_64" ]; then \
      LATEST_DIR=$(ls -d /opt/1cv8/x86_64/* 2>/dev/null | head -n 1) && \
      if [ -n "$LATEST_DIR" ]; then ln -sfn "$LATEST_DIR" /opt/1cv8/x86_64/current; fi \
    ; fi






# Создаем рабочие каталоги и declare volumes (для persistency)
RUN mkdir -p ${SRV1CV8_DATA} /var/log/1c
VOLUME ["${SRV1CV8_DATA}", "/var/log/1c"]

# Копируем supervisor и health endpoint
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY health_check.py /opt/healthcheck/health_check.py
RUN chmod +x /opt/healthcheck/health_check.py

# Экспонируем стандартные порты 1С
EXPOSE 1540 1545 1560

# Docker healthcheck (предварительная проверка порта ragent)
# HEALTHCHECK --interval=15s --timeout=5s --start-period=20s --retries=3 \
#   CMD nc -z localhost ${SRV1CV8_PORT} || exit 1

# Запуск supervisor в foreground
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Задаем entrypoint
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]

# Команда по умолчанию
CMD ["supervisord", "-n", "-c", "/etc/supervisor/supervisord.conf"]
