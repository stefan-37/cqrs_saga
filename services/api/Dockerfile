FROM elixir:alpine

RUN apk add --no-cache inotify-tools

WORKDIR /app

RUN mix local.hex --force && mix local.rebar --force

COPY mix.exs mix.lock ./
RUN mix deps.get && mix deps.compile

COPY config config
COPY priv priv
COPY lib lib
RUN mix compile

EXPOSE 4000

CMD ["sh", "-c", "mix ecto.create --quiet && mix ecto.migrate && mix event_store.create --quiet && mix event_store.init --quiet && mix phx.server"]
