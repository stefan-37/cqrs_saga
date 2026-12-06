defmodule CqrsSagaWeb.AccountJSON do
  alias CqrsSaga.Accounts.Projections.{AccountOverview, TransactionLedger}

  def index(%{accounts: accounts}) do
    %{data: for(account <- accounts, do: data(account))}
  end

  def show(%{account: account}) do
    %{data: data(account)}
  end

  def transactions(%{transactions: transactions}) do
    %{data: for(tx <- transactions, do: transaction_data(tx))}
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

  defp transaction_data(%TransactionLedger{} = tx) do
    %{
      id: tx.id,
      account_id: tx.account_id,
      amount: tx.amount,
      transaction_type: tx.transaction_type,
      inserted_at: tx.inserted_at
    }
  end
end
