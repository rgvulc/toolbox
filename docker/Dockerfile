FROM debian:trixie-slim AS base

# Ensure that if any of the curl commands fail, the build fails
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

###############################
##                           ##
## COMMON INSTALLATION SETUP ##
##                           ##
###############################

RUN apt-get update \
&& apt-get install -y --no-install-recommends ca-certificates curl bash git zstd jq \
&& rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash rgvulc
USER rgvulc
WORKDIR /home/rgvulc

ENV PATH="/home/rgvulc/.local/bin:${PATH}"

###############################
##                           ##
## IMAGE-SPECIFIC STAGES     ##
##                           ##
###############################

FROM base AS claude
RUN curl -fsSL https://claude.ai/install.sh | bash

# Add skills
RUN mkdir -p /home/rgvulc/.claude/skills
COPY skills/ /home/rgvulc/.claude/skills/
COPY skills/forgejo-agent-access/scripts/fj /usr/local/bin/fj

WORKDIR /workspace
ENTRYPOINT ["claude"]


FROM base AS codex
ENV CODEX_NON_INTERACTIVE=1
RUN curl -fsSL https://chatgpt.com/codex/install.sh | sh

# Add skills
RUN curl -fsSL https://chatgpt.com/codex/install.sh | sh
COPY skills/ /etc/codex/skills/
COPY skills/forgejo-agent-access/scripts/fj /usr/local/bin/fj

WORKDIR /workspace
ENTRYPOINT ["codex"]


FROM base AS ollama
USER root
RUN curl -fsSL https://ollama.com/install.sh | sh
USER rgvulc
RUN mkdir -p /home/rgvulc/.ollama
ENV OLLAMA_HOST=0.0.0.0:11434
EXPOSE 11434
ENTRYPOINT ["ollama"]
CMD ["serve"]
# docker run -d --rm --name ollama -p 11434:11434 -v $HOME/.ollama:/home/rgvulc/.ollama ollama
# docker exec -it ollama ollama run gemma3:270m

FROM base AS pandoc
USER root
RUN apt-get update \
&& apt-get install -y --no-install-recommends \
    pandoc \
    texlive-latex-base \
    texlive-latex-recommended \
    texlive-latex-extra \
    texlive-fonts-recommended \
    texlive-fonts-extra \
    texlive-xetex \
    texlive-plain-generic \
    lmodern \
    fontconfig \
&& rm -rf /var/lib/apt/lists/*
USER rgvulc
WORKDIR /data
ENTRYPOINT ["pandoc"]
CMD ["--help"]
# docker run --rm -v "$PWD":/data pandoc resume.md -o resume.pdf


FROM base AS antigravity
RUN curl -fsSL https://antigravity.google/cli/install.sh | bash

# Add skills
RUN mkdir -p /home/rgvulc/.gemini/config/skills
COPY skills/ /home/rgvulc/.gemini/config/skills/
COPY skills/forgejo-agent-access/scripts/fj /usr/local/bin/fj

WORKDIR /workspace
ENTRYPOINT ["agy"]
