defmodule CqrsSagaWeb.Resolvers.Accounts do
  alias CqrsSaga.Accounts.Commands.OpenAccount
  alias CqrsSaga.App

  def list_accounts(_parent, _args, _resolution) do
    {:ok, CqrsSaga.Accounts.list_account_overview()}
  end

  def get_account(_parent, %{id: id}, _resolution) do
    {:ok, CqrsSaga.Accounts.get_account_overview(id)}
  end

  def create_account(_parent, %{initial_balance: balance}, %{
        context: %{current_user: user}
      }) do
    account_id = Ecto.UUID.generate()

    case App.dispatch(%OpenAccount{
           account_id: account_id,
           user_id: user.id,
           initial_balance: balance
         }) do
      :ok -> {:ok, account_id}
      {:error, reason} -> {:error, to_string(reason)}
    end
  end

  def create_account(_parent, _args, _resolution) do
    {:error, "unauthorized"}
  end
end
