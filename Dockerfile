ARG ORY_KRATOS_TAG=v25.4.0

ARG JWKS_PORT=4075
ARG KRATOS_PUBLIC_PORT=4433
ARG KRATOS_ADMIN_PORT=4434

FROM oryd/kratos:${ORY_KRATOS_TAG} AS serve

ARG JWKS_PORT
ARG KRATOS_PUBLIC_PORT
ARG KRATOS_ADMIN_PORT

# Install darkhttpd HTTP server to serve JWKS file
USER root
RUN apk update --no-cache && \
    apk add --no-cache darkhttpd
USER ory

# Symlink JWKS file for HTTP server
WORKDIR /keys/.well-known
RUN ln -s /etc/config/kratos/jwks.json /keys/.well-known/jwks.json
# Create entrypoint script to run HTTP server and Kratos
WORKDIR /app
RUN echo '#!/bin/sh' > entrypoint.sh && \
  echo "# Start basic HTTP server to serve JWKS JSON file" >> entrypoint.sh && \
  echo "darkhttpd /keys --port ${JWKS_PORT} --daemon" >> entrypoint.sh && \
  echo "# Start Ory Kratos server using config file and ports" >> entrypoint.sh && \
  echo "export SERVE_PUBLIC_PORT=${KRATOS_PUBLIC_PORT}" >> entrypoint.sh && \
  echo "export SERVE_ADMIN_PORT=${KRATOS_ADMIN_PORT}" >> entrypoint.sh && \
  echo "kratos serve -c /etc/config/kratos/kratos.yml --dev --watch-courier" >> entrypoint.sh && \
  chmod +x entrypoint.sh
# Copy the custom claim mapper
COPY session-claims.jsonnet /app/session-claims.jsonnet

EXPOSE ${JWKS_PORT}
EXPOSE ${KRATOS_PUBLIC_PORT}
EXPOSE ${KRATOS_ADMIN_PORT}

ENTRYPOINT ["/app/entrypoint.sh"]
