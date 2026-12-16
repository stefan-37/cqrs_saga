defmodule Mix.Tasks.Projections.Reset do
  use Mix.Task

  alias CqrsSaga.Accounts.Projectors.{AccountOverview, TransactionLedger, TransferOverview}

  @shortdoc "Reset read model projections so they replay on next start"

  @impl Mix.Task
  def run(_args) do
    Application.put_env(:cqrs_saga, :start_projectors, false)
    Mix.Task.run("app.start")

    for {mod, name} <- [
          {AccountOverview, "Accounts.Projectors.AccountOverview"},
          {TransferOverview, "Accounts.Projectors.TransferOverview"},
          {TransactionLedger, "Accounts.Projectors.TransactionLedger"}
        ] do
      :ok = mod.before_reset()
      Commanded.EventStore.delete_subscription(CqrsSaga.App, :all, name)
      Mix.shell().info("Reset #{name}")
    end
  end
end
