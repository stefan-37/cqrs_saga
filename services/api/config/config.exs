# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :cqrs_saga,
  ecto_repos: [CqrsSaga.Repo],
  event_stores: [CqrsSaga.EventStore],
  generators: [timestamp_type: :utc_datetime]

config :cqrs_saga, CqrsSaga.App,
  event_store: [
    adapter: Commanded.EventStore.Adapters.EventStore,
    event_store: CqrsSaga.EventStore
  ],
  pubsub: :local,
  registry: :local

config :cqrs_saga, CqrsSaga.EventStore,
  serializer: Commanded.Serialization.JsonSerializer,
  column_data_type: "jsonb"

config :commanded_ecto_projections, repo: CqrsSaga.Repo

# Configure the endpoint
config :cqrs_saga, CqrsSagaWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: CqrsSagaWeb.ErrorHTML, json: CqrsSagaWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: CqrsSaga.PubSub,
  live_view: [signing_salt: "2rEoTFTt"]

config :ueberauth, Ueberauth,
  providers: [
    google: {Ueberauth.Strategy.Google, [default_scope: "email profile"]}
  ]

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :cqrs_saga, CqrsSaga.Mailer, adapter: Swoosh.Adapters.Local

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
