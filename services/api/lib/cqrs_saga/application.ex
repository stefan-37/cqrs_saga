defmodule CqrsSaga.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false
  alias CqrsSaga.Accounts.Projectors.TransactionLedger
  alias CqrsSaga.Accounts.Projectors.TransferOverview
  alias CqrsSaga.Accounts.ProcessManagers.TransferMoney
  alias CqrsSaga.Accounts.Projectors.AccountOverview

  use Application

  @impl true
  def start(_type, _args) do
    projectors =
      if Application.get_env(:cqrs_saga, :start_projectors, true) do
        [AccountOverview, TransferOverview, TransactionLedger]
      else
        []
      end

    children =
      [
        CqrsSagaWeb.Telemetry,
        {Redix,
         {Application.get_env(:cqrs_saga, :redis_url, "redis://localhost:6379"), [name: :redix]}},
        CqrsSaga.Repo,
        CqrsSaga.App,
        TransferMoney,
        {Task.Supervisor, name: CqrsSaga.TaskSupervisor}
      ] ++
        projectors ++
        [
          {DNSCluster, query: Application.get_env(:cqrs_saga, :dns_cluster_query) || :ignore},
          {Phoenix.PubSub, name: CqrsSaga.PubSub},
          # Start a worker by calling: CqrsSaga.Worker.start_link(arg)
          # {CqrsSaga.Worker, arg},
          # Start to serve requests, typically the last entry
          CqrsSagaWeb.Endpoint
        ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: CqrsSaga.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    CqrsSagaWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
