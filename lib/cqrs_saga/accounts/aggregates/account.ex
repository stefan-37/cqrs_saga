defmodule CqrsSaga.Accounts.Aggregates.Account do
  defstruct [:account_id, :user_id, :balance, :status]

  alias CqrsSaga.Accounts.Events.MoneyTransferred
  alias CqrsSaga.Accounts.Events.MoneyRefunded
  alias __MODULE__, as: Account
  alias CqrsSaga.Accounts.Events.{AccountOpened, MoneyDeposited, MoneyWithdrawn}

  def apply(%Account{} = account, %AccountOpened{} = event) do
    %Account{
      account
      | account_id: event.account_id,
        user_id: event.user_id,
        balance: event.initial_balance,
        status: "opened"
    }
  end

  def apply(%Account{} = account, %MoneyDeposited{} = event) do
    %Account{
      account
      | balance: account.balance + event.balance
    }
  end

  def apply(%Account{} = account, %MoneyWithdrawn{} = event) do
    %Account{
      account
      | balance: account.balance - event.amount
    }
  end

  def apply(%Account{} = account, %MoneyRefunded{} = event) do
    %Account{
      account
      | balance: account.balance + event.amount
    }
  end

  def apply(%Account{} = account, %MoneyTransferred{}), do: account
end
