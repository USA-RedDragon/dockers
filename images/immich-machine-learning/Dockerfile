FROM docker.io/library/python:3.11.18-slim-bookworm@sha256:239247b4474bd06f64928957080b8b3f0e6b889288c1d1c9cbe77ad489628254 AS python
FROM python AS opencv
# ML and RapidOCR use still images; disable FFmpeg in both installed OpenCV distributions.
RUN apt-get update && apt-get install -y --no-install-recommends build-essential cmake git ninja-build pkg-config && rm -rf /var/lib/apt/lists/*
# The 4.13.0.92 release has wheels but no sdist on PyPI. Tag 92 pins its source and submodules.
RUN git clone --branch 92 --depth 1 --recurse-submodules --shallow-submodules https://github.com/opencv/opencv-python.git /src \
    && test "$(git -C /src rev-parse HEAD)" = 4ddfc013fd1f13d9b9e379dbebf2cdbeb052e7f8 \
    && python -m pip install --no-cache-dir 'numpy==2.0.2' 'scikit-build==0.18.1' 'setuptools==59.2.0' wheel packaging
ENV CMAKE_BUILD_PARALLEL_LEVEL=5 CMAKE_ARGS=-DWITH_FFMPEG=OFF
RUN python -m pip wheel --no-cache-dir --no-deps --no-build-isolation --no-binary=opencv-python \
      --wheel-dir=/wheels opencv-python==4.11.0.86 \
    && ENABLE_HEADLESS=1 python -m pip wheel --no-cache-dir --no-deps --no-build-isolation --wheel-dir=/wheels /src \
    && test -e /wheels/opencv_python-4.11.0.86-*.whl \
    && test -e /wheels/opencv_python_headless-4.13.0.92-*.whl

FROM ghcr.io/immich-app/immich-machine-learning:v2.7.5@sha256:a2501141440f10516d329fdfba2c68082e19eb9ba6016c061ac80d23beadf7f3
RUN --mount=type=bind,from=python,source=/usr/local,target=/mnt/python \
    --mount=type=bind,from=opencv,source=/wheels,target=/mnt/wheels \
    set -eu; \
    apt-get update; apt-get -y upgrade; rm -rf /var/lib/apt/lists/*; \
    cp -a /mnt/python/bin/python3.11 /usr/local/bin/; \
    cp -a /mnt/python/lib/libpython*.so* /usr/local/lib/; \
    find /usr/local/lib/python3.11 -mindepth 1 -maxdepth 1 ! -name site-packages -exec rm -rf {} +; \
    find /mnt/python/lib/python3.11 -mindepth 1 -maxdepth 1 ! -name site-packages -exec cp -a -t /usr/local/lib/python3.11/ {} +; \
    sed -i -E 's/^version( = ).*$/version\13.11.18/; s/^version_info( = ).*$/version_info\13.11.18/' /opt/venv/pyvenv.cfg; \
    /usr/local/bin/python -m pip --python /opt/venv/bin/python uninstall -y opencv-python opencv-python-headless; \
    /usr/local/bin/python -m pip --python /opt/venv/bin/python install --no-deps --no-cache-dir /mnt/wheels/opencv_python-*.whl; \
    /usr/local/bin/python -m pip --python /opt/venv/bin/python install --no-deps --no-cache-dir /mnt/wheels/opencv_python_headless-*.whl; \
    /usr/local/bin/python -m pip --python /opt/venv/bin/python install --no-deps --no-cache-dir --upgrade \
      anyio==4.14.2 certifi==2026.10.18 pillow==13.0.0; \
    /opt/venv/bin/python -c 'import cv2, pathlib, re, subprocess; info=cv2.getBuildInformation(); print("\n".join(line for line in info.splitlines() if "FFMPEG" in line or "Video I/O" in line)); assert not re.search(r"^\s*FFMPEG:\s+YES\b", info, re.M); p=pathlib.Path(cv2.__file__).parent; so=next(p.glob("cv2*.so")); assert not re.search(r"libav(codec|format|util)|libswscale", subprocess.check_output(["ldd", str(so)], text=True))'

# 25.1.0 can deadlock the first worker at fork when its control thread is active.
# 25.2.0 includes https://github.com/benoitc/gunicorn/pull/3520.
RUN --mount=type=bind,source=tests,target=/fixture \
    /usr/local/bin/python -m pip --python /opt/venv/bin/python install --no-deps --no-cache-dir --upgrade gunicorn==25.2.0 \
    && /opt/venv/bin/python /fixture/probe.py
