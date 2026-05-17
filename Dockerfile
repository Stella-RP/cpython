FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    build-essential git pkg-config \
    libssl-dev zlib1g-dev libbz2-dev \
    libreadline-dev libsqlite3-dev libffi-dev \
    liblzma-dev tk-dev uuid-dev xz-utils \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# рабочая директория сборки
WORKDIR /src

RUN git clone https://github.com/Stella-RP/cpython.git .
RUN git checkout my_3.14.4

RUN ./configure \
    --prefix=/opt/python \
    --enable-optimizations \
    --with-lto \
    --disable-gil \
    --enable-ipv6 \
    --with-system-ffi \
    --with-ensurepip=install && \
    make -j$(nproc) build_all && \
    make -j$(nproc) install

# удаляем исходники (чистый image)
RUN rm -rf /src

ENV PATH="/opt/python/bin:$PATH"

WORKDIR /app

CMD ["python3", "--version"]