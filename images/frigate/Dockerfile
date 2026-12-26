# syntax=docker/dockerfile:1.19@sha256:b6afd42430b15f2d2a4c5a02b919e98a525b785b1aaff16747d2f623364e39b6
# Adapted from blakeblackshear/frigate v0.18.2 docker/main/Dockerfile.
# Intel Arc / amd64. Preserve CPython 3.11 for the upstream TFLite wheel.
ARG PYTHON=python:3.11-slim-trixie@sha256:d53230baf257e695b3d3096b8bfe47bb24ebde171eb74b9d3c5164cf017849cf
FROM ghcr.io/blakeblackshear/frigate:0.18.2@sha256:fd60f99ffd4eb6c42360ed4e14953e270586f239309ab3983e55b2e97ffac09a AS release
FROM ${PYTHON} AS base
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get -y upgrade && rm -rf /var/lib/apt/lists/*

FROM base AS source
ADD --checksum=sha256:fb5a04196c4be1dd332d4762e692ebb51fb5e949fafc2f3159830d44583ab005 https://github.com/blakeblackshear/frigate/archive/cfa08c56b23d23280c3d0a218e5a43182c97445b.tar.gz /src.tgz
WORKDIR /src
RUN tar -xzf /src.tgz --strip-components=1 && printf 'VERSION = "0.18.2-cfa08c5"\n' > frigate/version.py

FROM base AS nginx
# Both Kaltura repos disappeared. Backport Frigate's replacement VOD module
# and matching query-string propagation without changing auth_request.
ADD --chmod=755 --checksum=sha256:66c8a364d0d665368f62f32dbee9c77b7581e4043cc8ceabbb208ff62f0f01d8 https://raw.githubusercontent.com/blakeblackshear/frigate/7e057958aea3de6ac31e6cc62614b21f51ceb12c/docker/main/build_nginx.sh /build_nginx.sh
RUN sed -i 's/1.30.7/1.30.9/; s/== "12"/== "13"/; s/apt-get -yqq build-dep nginx/apt-get install -y --no-install-recommends build-essential patch libssl-dev libpcre2-dev zlib1g-dev/; s/$(nproc)/4/' /build_nginx.sh && /build_nginx.sh

FROM golang:1.27.5-trixie@sha256:9e90ede802d84ae4c908cea5ebd9751386bd5c925d94e51c45b38844341e4e50 AS tools
ENV CGO_ENABLED=0 GOMAXPROCS=4 GOBIN=/out
RUN --mount=type=cache,target=/go/pkg/mod --mount=type=cache,target=/root/.cache/go-build \
    go install -trimpath -ldflags='-s -w' github.com/AlexxIT/go2rtc@v1.9.15 && \
    go install -trimpath -ldflags='-s -w' github.com/mikefarah/yq/v4@v4.55.1 && \
    git clone https://github.com/home-assistant/tempio && cd tempio && \
    git checkout b496aeb559207bd50dc5f585a8790bfcb0c354ac && \
    go get golang.org/x/crypto@v0.58.0 && go install -trimpath -ldflags='-s -w' .

FROM base AS wget
ARG TARGETARCH
RUN apt-get update && apt-get install -y --no-install-recommends wget xz-utils
COPY --from=source /src/docker/main/install_s6_overlay.sh /install_s6_overlay.sh
RUN /install_s6_overlay.sh
# BtbN month-end builds have two years of retention. Frigate falls back to
# DEFAULT_FFMPEG_VERSION for bare aliases that are no longer bundled.
ADD --checksum=sha256:85073619134aceab23f39b27e60fc7fed27a59e15b40ad12555b172bf4b595a5 https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/autobuild-2026-11-30-12-45/ffmpeg-n9.1-7-gb19b76de55-linux64-gpl-shared-9.1.tar.xz /ffmpeg.tar.xz
RUN mkdir -p /rootfs/usr/lib/ffmpeg/9.1 && tar -xJf /ffmpeg.tar.xz --strip-components=1 -C /rootfs/usr/lib/ffmpeg/9.1

FROM base AS wheels
RUN apt-get update && apt-get install -y --no-install-recommends git build-essential libsqlite3-dev
COPY --from=source /src/docker/main/requirements*.txt /deps/
RUN sed -i 's|py3nvml#|py3nvml@0545dfd39858c1552aaabc52ea3fbcb7f5714853#|' /deps/requirements-wheels.txt && \
    pip install --no-cache-dir -r /deps/requirements.txt && \
    pip wheel --no-cache-dir -w /wheels -r /deps/requirements-wheels.txt certifi==2026.11.20 pillow==13.0.0 h2 pysqlite3==0.5.3

# The Python 3.11 wheels still vendor FFmpeg 8.1 and 5.1 respectively.
FROM wheels AS pyav
RUN apt-get update && apt-get install -y --no-install-recommends pkg-config
# FFmpeg 9.1's hwcontext_cuda.h needs full CUarray declarations, not the
# forward declarations in PyAV 18. Use real headers only at compile time.
RUN pip install --no-cache-dir --target=/headers nvidia-cuda-runtime-cu12==12.9.79
ENV PKG_CONFIG_PATH=/ffmpeg/lib/pkgconfig CFLAGS="-include /headers/nvidia/cuda_runtime/include/cuda.h"
RUN --mount=type=bind,from=wget,source=/rootfs/usr/lib/ffmpeg/9.1,target=/ffmpeg \
    pip wheel --no-deps --no-cache-dir --no-binary=av -w /rebuilt av==18.1.1

# Frigate uses ffprobe for RTSP and falls back to it on other inputs.
# One headless contrib wheel provides both cv2 and cv2.face without Qt.
FROM wheels AS opencv
RUN pip install --no-cache-dir 'cmake<4' ninja wheel 'setuptools<81' numpy==1.26.4
ENV ENABLE_CONTRIB=1 ENABLE_HEADLESS=1 CMAKE_BUILD_PARALLEL_LEVEL=4 \
    CMAKE_ARGS="-DWITH_FFMPEG=OFF -DWITH_IPP=OFF -DWITH_ITT=OFF -DBUILD_LIST=python3,videoio,face,dnn,imgcodecs,objdetect,video,calib3d,photo -DCPU_DISPATCH= -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF"
RUN --mount=type=tmpfs,target=/tmp pip wheel --no-cache-dir --no-build-isolation --no-deps --no-binary=opencv-contrib-python-headless -w /rebuilt opencv-contrib-python-headless==4.11.0.86

FROM base AS deps
ARG TARGETARCH
# https://github.com/NVIDIA/nvidia-docker/wiki/Installation-(Native-GPU-Support)
ENV NVIDIA_VISIBLE_DEVICES=all
ENV NVIDIA_DRIVER_CAPABILITIES="compute,video,utility"

# Disable tokenizer parallelism warning
# https://stackoverflow.com/questions/62691279/how-to-disable-tokenizers-parallelism-true-false-warning/72926996#72926996
ENV TOKENIZERS_PARALLELISM=true
# https://github.com/huggingface/transformers/issues/27214
ENV TRANSFORMERS_NO_ADVISORY_WARNINGS=1

# Set OpenCV ffmpeg loglevel to fatal: https://ffmpeg.org/doxygen/trunk/log_8h.html
ENV OPENCV_FFMPEG_LOGLEVEL=8

# Set NumPy to ignore getlimits warning
ENV PYTHONWARNINGS="ignore:::numpy.core.getlimits"

# Set HailoRT to disable logging
ENV HAILORT_LOGGER_PATH=NONE

# TensorFlow C++ logging suppression (must be set before import)
# TF_CPP_MIN_LOG_LEVEL: 0=all, 1=INFO+, 2=WARNING+, 3=ERROR+ (we use 3 for errors only)
ENV TF_CPP_MIN_LOG_LEVEL=3
# Suppress verbose logging from TensorFlow C++ code
ENV TF_CPP_MIN_VLOG_LEVEL=3
# Disable oneDNN optimization messages ("optimized with oneDNN...")
ENV TF_ENABLE_ONEDNN_OPTS=0
# Suppress AutoGraph verbosity during conversion
ENV AUTOGRAPH_VERBOSITY=0
# Google Logging (GLOG) suppression for TensorFlow components
ENV GLOG_minloglevel=3
ENV GLOG_logtostderr=0

ENV PATH="/usr/local/go2rtc/bin:/usr/local/tempio/bin:/usr/local/nginx/sbin:${PATH}"

# Keep the exact Arc compute runtime from upstream install_deps.sh.
COPY --from=source /src/docker/main/install_deps.sh /tmp/install_deps.sh
RUN test "$TARGETARCH" = amd64 && sed -i 's/^Components: main$/Components: main contrib non-free non-free-firmware/' /etc/apt/sources.list.d/debian.sources && \
    apt-get update && apt-get install -y --no-install-recommends \
    procps vainfo locales tzdata libxml2 curl lsof jq nethogs libgl1 libglib2.0-0t64 libusb-1.0-0 libgomp1 \
    intel-gpu-tools onevpl-tools libva-drm2 intel-media-va-driver-non-free libmfx-gen1.2 libvpl2 \
    ocl-icd-libopencl1 libtbb12 libvulkan1 libsqlite3-0 libxcb1 libxext6 && \
    cd /tmp && awk '/wget https:\/\/github.com\/intel\// && /26.14.37833.4|v2.32.7/ {print $2}' install_deps.sh | xargs -n1 curl -fsSLO && \
    test "$(ls *.deb | wc -l)" = 5 && apt-get install -y ./*.deb && ldconfig && \
    rm -rf /var/lib/apt/lists/* /tmp/*.deb /tmp/install_deps.sh
ENV DEFAULT_FFMPEG_VERSION="9.1" INCLUDED_FFMPEG_VERSIONS="9.1"
RUN --mount=type=bind,from=wheels,source=/wheels,target=/deps/wheels \
    --mount=type=bind,from=pyav,source=/rebuilt,target=/pyav \
    --mount=type=bind,from=opencv,source=/rebuilt,target=/opencv \
    pip install --no-cache-dir --no-index $(ls /deps/wheels/*.whl | grep -Ev '/(av-|opencv_)') /pyav/*.whl /opencv/*.whl && pip check
COPY --from=nginx /usr/local/nginx/ /usr/local/nginx/
COPY --from=tools /out/yq /usr/local/bin/yq
COPY --from=tools /out/go2rtc /usr/local/go2rtc/bin/go2rtc
COPY --from=tools /out/tempio /usr/local/tempio/bin/tempio
COPY --from=wget /rootfs/ /
# Reuse only same-release model assets, sqlite-vec and the generated UI.
COPY --from=release /openvino-model/ /openvino-model/
COPY --from=release /*.tflite /*labelmap.txt /
COPY --from=release /usr/local/lib/vec0.so /usr/local/lib/
COPY --from=source /src/docker/main/rootfs/ /
RUN python3 - <<'PY'
from pathlib import Path
conf = Path('/usr/local/nginx/conf/nginx.conf')
src = conf.read_text()
start = src.index('secure_token $args;')
end = src.index('add_header Cache-Control', start)
conf.write_text(src[:start] + """vod_hls_version 6;
            sub_filter_types application/vnd.apple.mpegurl;
            sub_filter_once off;
            sub_filter '.m3u8' '.m3u8$is_args$args';
            sub_filter '.m4s' '.m4s$is_args$args';
            sub_filter '.mp4"' '.mp4$is_args$args"';

            """ + src[end:])
PY
RUN echo /usr/lib/ffmpeg/9.1/lib > /etc/ld.so.conf.d/ffmpeg.conf && ldconfig && nginx -v && go2rtc -version && yq --version && /usr/lib/ffmpeg/9.1/bin/ffmpeg -hide_banner -hwaccels | grep vaapi
EXPOSE 5000
EXPOSE 8554
EXPOSE 8555/tcp 8555/udp

# Configure logging to prepend timestamps, log to stdout, keep 0 archives and rotate on 10MB
ENV S6_LOGGING_SCRIPT="T 1 n0 s10000000 T"
# Do not fail on long-running download scripts
ENV S6_CMD_WAIT_FOR_SERVICES_MAXTIME=0

ENTRYPOINT ["/init"]
CMD []

HEALTHCHECK --start-period=300s --start-interval=5s --interval=15s --timeout=5s --retries=3 \
    CMD test -f /dev/shm/.frigate-is-stopping && exit 0; curl --fail --silent --show-error http://127.0.0.1:5000/api/version || exit 1

FROM deps AS frigate
WORKDIR /opt/frigate/
COPY --from=source /src/frigate frigate/
COPY --from=source /src/migrations migrations/
COPY --from=release /opt/frigate/web/ web/
RUN python3 -c 'import cv2, av, openvino, frigate.app; assert av.library_versions["libavcodec"][0] == 63; assert cv2.face.createFacemarkLBF(); print(av.library_versions)'