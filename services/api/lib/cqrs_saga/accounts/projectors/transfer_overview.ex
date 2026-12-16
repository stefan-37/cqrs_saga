defmodule CqrsSaga.Accounts.Projectors.TransferOverview do
  alias CqrsSaga.Repo
  alias CqrsSaga.Accounts.Events.{MoneyDeposited, MoneyTransferred, TransferFailed}
  alias CqrsSaga.Accounts.Projections.TransferOverview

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

  project(%TransferFailed{transfer_id: tx_id}, _metadata, fn multi ->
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
  def after_update(%MoneyDeposited{transaction_id: tx_id}, metadata, %{
        transfer_overview: {1, [%TransferOverview{webhook_url: url}]}
      })
      when is_binary(tx_id) and is_binary(url) do
    notify_webhook(url, metadata, tx_id)
  end

  def after_update(%TransferFailed{transfer_id: tx_id}, metadata, %{
        transfer_overview: {1, [%TransferOverview{webhook_url: url}]}
      })
      when is_binary(tx_id) and is_binary(url) do
    notify_webhook(url, metadata, tx_id)
  end

  def after_update(_event, _metadata, _changes), do: :ok

  defp notify_webhook(url, %{created_at: created_at}, tx_id) do
    if DateTime.diff(DateTime.utc_now(), created_at, :second) < 60 do
      Task.Supervisor.start_child(CqrsSaga.TaskSupervisor, fn ->
        Req.post(url, json: %{transaction_id: tx_id, status_url: "/api/transfers/#{tx_id}"})
      end)
    end

    :ok
  end

  @impl Commanded.Event.Handler
  def before_reset do
    {:ok, :reset} =
      Repo.transact(fn ->
        Repo.delete_all(TransferOverview)

        Repo.delete_all(
          from t in "projection_versions",
            where: t.projection_name == "Accounts.Projectors.TransferOverview"
        )

        {:ok, :reset}
      end)

    :ok
  end
end
