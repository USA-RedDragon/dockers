FROM docker.io/library/telegraf:1.41.0@sha256:ee9a722c3624091e0cd106ebcd3197924d5f54c329f9011c3a392abf96790c6e AS telegraf
FROM ghcr.io/sdr-enthusiasts/docker-adsb-ultrafeeder:telegraf-build-1007@sha256:531040d2d0c8772dc396e858e4d8b9a8b62660f9923557f813e791027e7f38d9
COPY --from=telegraf /usr/bin/telegraf /usr/bin/telegraf
