FROM ubuntu:24.04

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        less \
        man-db \
        manpages \
        passwd \
        util-linux \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash instructor \
    && useradd --create-home --shell /bin/bash ta \
    && useradd --create-home --shell /bin/bash student

COPY lab/starter/ /opt/course-lab-starter/
COPY lab/bin/lab-entrypoint /usr/local/bin/lab-entrypoint
COPY lab/bin/lab-reset /usr/local/bin/lab-reset
COPY lab/bin/as-role /usr/local/bin/as-role
COPY lab/bin/show-lab /usr/local/bin/show-lab

RUN chmod 0755 \
        /usr/local/bin/lab-entrypoint \
        /usr/local/bin/lab-reset \
        /usr/local/bin/as-role \
        /usr/local/bin/show-lab \
    && chmod 0644 /opt/course-lab-starter/*

WORKDIR /srv/course-lab
ENTRYPOINT ["lab-entrypoint"]
CMD ["sleep", "infinity"]
