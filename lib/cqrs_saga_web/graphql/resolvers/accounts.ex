defmodule CqrsSagaWeb.Resolvers.Accounts do
  def list_accounts(_parent, _args, _resolution) do
    {:ok, CqrsSaga.Accounts.list_account_overview()}
  end

  def get_account(_parent, %{id: id}, _resolution) do
    {:ok, CqrsSaga.Accounts.get_account_overview(id)}
  end
end
