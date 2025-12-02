FROM debian:stable-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    spamassassin \
    spamc \
    gnupg \
    libmail-spf-perl \
    libnet-dns-perl \
    netbase \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -u 1000 -ms /bin/bash spamd || true
RUN mkdir -p /var/log/spamassassin \
    && mkdir -p /var/lib/spamassassin \
    && mkdir -p /etc/spamassassin

RUN chown -R spamd:spamd /var/log/spamassassin \
    && chown -R spamd:spamd /var/lib/spamassassin \
    && chown -R spamd:spamd /etc/spamassassin

USER spamd
RUN sa-update
USER root
EXPOSE 783

CMD ["/bin/bash", "-c", "spamd --username=spamd --ip-address=0.0.0.0 --allowed-ips=0.0.0.0/0 -s stderr 2>&1 | tee -a /var/log/spamassassin/spamd.log"]