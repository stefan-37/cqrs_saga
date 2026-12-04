defmodule CqrsSagaWeb.AccountJSON do
  alias CqrsSaga.Accounts.Projections.AccountOverview

  def index(%{accounts: accounts}) do
    %{data: for(account <- accounts, do: data(account))}
  end

  def show(%{account: account}) do
    %{data: data(account)}
  end

  defp data(%AccountOverview{} = account) do
    %{
      id: account.id,
      user_id: account.user_id,
      user_name: account.user_name,
      balance: account.balance,
      status: account.status,
      transaction_count: account.transaction_count
    }
  end
end
