defmodule CqrsSaga.Accounts.Projectors.AccountOverview do
  alias CqrsSaga.Repo
  alias CqrsSaga.Accounts.Events.MoneyRefunded
  alias CqrsSaga.Accounts.Events.{AccountOpened, MoneyDeposited, MoneyWithdrawn}
  alias CqrsSaga.Accounts.Projections.AccountOverview
  alias CqrsSaga.Accounts.User

  use Commanded.Projections.Ecto,
    application: CqrsSaga.App,
    repo: CqrsSaga.Repo,
    name: "Accounts.Projectors.AccountOverview"

  import Ecto.Query

  project(%AccountOpened{} = event, _metadata, fn multi ->
    multi
    |> Ecto.Multi.run(:user, fn repo, _changes ->
      case repo.get(User, event.user_id) do
        nil -> {:error, :user_not_found}
        user -> {:ok, user}
      end
    end)
    |> Ecto.Multi.insert(:account_overview, fn %{user: user} ->
      %AccountOverview{
        id: event.account_id,
        user_id: user.id,
        user_name: user.name,
        balance: event.initial_balance,
        status: "opened",
        transaction_count: 0
      }
    end)
  end)

  project(%MoneyDeposited{} = event, _metadata, fn multi ->
    Ecto.Multi.update_all(
      multi,
      :account_overview,
      from(a in AccountOverview, where: a.id == ^event.account_id),
      inc: [balance: event.amount, transaction_count: 1],
      set: [updated_at: DateTime.utc_now(:second)]
    )
  end)

  project(%MoneyWithdrawn{} = event, _metadata, fn multi ->
    Ecto.Multi.update_all(
      multi,
      :account_overview,
      from(a in AccountOverview, where: a.id == ^event.account_id),
      inc: [balance: -event.amount, transaction_count: 1],
      set: [updated_at: DateTime.utc_now(:second)]
    )
  end)

  project(%MoneyRefunded{} = event, _metadata, fn multi ->
    Ecto.Multi.update_all(
      multi,
      :account_overview,
      from(a in AccountOverview, where: a.id == ^event.account_id),
      inc: [balance: event.amount],
      set: [updated_at: DateTime.utc_now(:second)]
    )
  end)

  @impl Commanded.Event.Handler
  def before_reset do
    {:ok, :reset} =
      Repo.transact(fn ->
        Repo.delete_all(AccountOverview)

        Repo.delete_all(
          from t in "projection_versions",
            where: t.projection_name == "Accounts.Projectors.AccountOverview"
        )

        {:ok, :reset}
      end)

    :ok
  end
end
