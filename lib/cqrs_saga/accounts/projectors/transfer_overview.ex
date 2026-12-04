defmodule CqrsSaga.Accounts.Projectors.TransferOverview do
  alias CqrsSaga.Accounts.Events.MoneyRefunded
  alias CqrsSaga.Accounts.Events.MoneyDeposited
  alias CqrsSaga.Accounts.Projections.TransferOverview
  alias CqrsSaga.Accounts.Events.MoneyTransferred

  use Commanded.Projections.Ecto,
    application: CqrsSaga.App,
    repo: CqrsSaga.Repo,
    name: "Accounts.Projectors.TransferOverview"

  import Ecto.Query

  project(%MoneyTransferred{} = event, _metadata, fn multi ->
    Ecto.Multi.insert(
      multi,
      :transfer_overview,
      %TransferOverview{
        from_account_id: event.from_account_id,
        to_account_id: event.to_account_id,
        amount: event.amount,
        id: event.transaction_id,
        status: "pending",
        webhook_url: event.webhook_url
      }
    )
  end)

  project(%MoneyDeposited{transaction_id: tx_id}, _metadata, fn multi ->
    if tx_id do
      Ecto.Multi.update_all(
        multi,
        :transfer_overview,
        from(t in TransferOverview, where: t.id == ^tx_id, select: t),
        set: [status: "completed", updated_at: DateTime.utc_now(:second)]
      )
    else
      multi
    end
  end)

  project(%MoneyRefunded{transaction_id: tx_id}, _metadata, fn multi ->
    if tx_id do
      Ecto.Multi.update_all(
        multi,
        :transfer_overview,
        from(t in TransferOverview, where: t.id == ^tx_id, select: t),
        set: [status: "failed", updated_at: DateTime.utc_now(:second)]
      )
    else
      multi
    end
  end)

  @impl Commanded.Projections.Ecto
  def after_update(%event_mod{transaction_id: tx_id}, _metadata, %{
        transfer_overview: {1, [%TransferOverview{webhook_url: url}]}
      })
      when event_mod in [MoneyDeposited, MoneyRefunded] and is_binary(url) do
    Task.Supervisor.start_child(CqrsSaga.TaskSupervisor, fn ->
      Req.post(url, json: %{transaction_id: tx_id, status_url: "/api/transfers/#{tx_id}"})
    end)

    :ok
  end

  def after_update(_event, _metadata, _changes), do: :ok
end
