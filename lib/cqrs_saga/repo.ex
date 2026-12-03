defmodule CqrsSaga.Repo do
  use Ecto.Repo,
    otp_app: :cqrs_saga,
    adapter: Ecto.Adapters.Postgres
end
