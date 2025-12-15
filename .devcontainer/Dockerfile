FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    xdvik-ja \ 
    evince \
    texlive-full \
    # texlive-lang-cjk \
    # texlive-latex-extra \
    # texlive-extra-utils \
    latexmk \
    language-pack-ja \
    wget \
    xzdec \
    git \
    cpanminus \
    make \
    perl \
    curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js LTS (v22.x) using NodeSource official method
RUN curl -fsSL https://deb.nodesource.com/setup_lts.x -o nodesource_setup.sh \
    && bash nodesource_setup.sh \
    && apt-get install -y nodejs \
    && rm nodesource_setup.sh

# RUN tlmgr update --self
RUN tlmgr init-usertree
RUN kanji-config-updmap-sys ipaex

WORKDIR /workdir

VOLUME ["/workdir"]

CMD ["bash"]