FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    curl \
    ca-certificates \
    libgmp10 \
    expect \
    python3 \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash simplex && \
    mkdir -p /home/simplex/.simplex /home/simplex/bin && \
    chown -R simplex:simplex /home/simplex

WORKDIR /home/simplex
USER simplex

RUN curl -o- https://raw.githubusercontent.com/simplex-chat/simplex-chat/stable/install.sh | bash

ENV PATH="/home/simplex/.local/bin:${PATH}"

USER root
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh
COPY --chmod=755 init-user.exp /usr/local/bin/init-user.exp
COPY --chmod=755 http-api.py /usr/local/bin/http-api.py
# Optional: a locally built simplex-chat in local-bin/ replaces the release
# installed above. local-bin/ holds only .gitkeep in the repo.
COPY local-bin/ /tmp/local-bin/
RUN if [ -f /tmp/local-bin/simplex-chat ]; then \
        install -m 755 -o simplex -g simplex /tmp/local-bin/simplex-chat /home/simplex/.local/bin/simplex-chat; \
    fi && rm -rf /tmp/local-bin
USER simplex

ENV SIMPLEX_USER=SimplexBot

VOLUME ["/home/simplex/.simplex"]
EXPOSE 5226

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
# The chat WebSocket API binds 127.0.0.1 (simplex-chat's default); only the
# token-checked HTTP API on 5226 is reachable from other containers.
CMD ["-p", "5225"]
