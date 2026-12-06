defmodule CqrsSaga.Accounts.Projectors.TransactionLedger do
  alias CqrsSaga.Repo

  alias CqrsSaga.Accounts.Events.{
    MoneyWithdrawn,
    MoneyDeposited,
    AccountOpened,
    MoneyRefunded
  }

  alias CqrsSaga.Accounts.Projections.TransactionLedger

  use Commanded.Projections.Ecto,
    application: CqrsSaga.App,
    repo: CqrsSaga.Repo,
    name: "Accounts.Projectors.TransactionLedger"

  import Ecto.Query

  project(%AccountOpened{} = event, _metadata, fn multi ->
    multi
    |> Ecto.Multi.insert(
      :transaction_ledger,
      %TransactionLedger{
        account_id: event.account_id,
        amount: event.initial_balance,
        transaction_type: "account_opened"
      }
    )
  end)

  project(%MoneyDeposited{} = event, _metadata, fn multi ->
    multi
    |> Ecto.Multi.insert(
      :transaction_ledger,
      %TransactionLedger{
        account_id: event.account_id,
        amount: event.amount,
        transaction_type: "money_deposited"
      }
    )
  end)

  project(%MoneyRefunded{} = event, _metadata, fn multi ->
    multi
    |> Ecto.Multi.insert(
      :transaction_ledger,
      %TransactionLedger{
        account_id: event.account_id,
        amount: event.amount,
        transaction_type: "money_refunded"
      }
    )
  end)

  project(%MoneyWithdrawn{} = event, _metadata, fn multi ->
    multi
    |> Ecto.Multi.insert(
      :transaction_ledger,
      %TransactionLedger{
        account_id: event.account_id,
        amount: event.amount,
        transaction_type: "money_withdrawn"
      }
    )
  end)

  @impl Commanded.Event.Handler
  def before_reset do
    {:ok, :reset} =
      Repo.transact(fn ->
        Repo.delete_all(TransactionLedger)

        Repo.delete_all(
          from t in "projection_versions",
            where: t.projection_name == "Accounts.Projectors.TransactionLedger"
        )

        {:ok, :reset}
      end)

    :ok
  end
end
