defmodule CqrsSaga.Accounts.Aggregates.Account do
  defstruct [:account_id, :user_id, :balance, :status]

  alias CqrsSaga.Accounts.Events.MoneyWithdrawn
  alias CqrsSaga.Accounts.Commands.WithdrawMoney
  alias CqrsSaga.Accounts.Events.MoneyDeposited
  alias CqrsSaga.Accounts.Commands.DepositMoney
  alias CqrsSaga.Accounts.Events.AccountOpened
  alias __MODULE__, as: Account
  alias CqrsSaga.Accounts.Commands.OpenAccount

  def execute(%Account{account_id: nil}, %OpenAccount{initial_balance: balance})
      when not is_integer(balance) or balance < 0 do
    {:error, :invalid_initial_balance}
  end

  def execute(%Account{account_id: nil}, %DepositMoney{}) do
    {:error, :account_not_found}
  end

  def execute(%Account{account_id: nil}, %WithdrawMoney{}) do
    {:error, :account_not_found}
  end

  def execute(%Account{}, %DepositMoney{balance: balance})
      when not is_integer(balance) or balance <= 0 do
    {:error, :invalid_balance}
  end

  def execute(%Account{}, %WithdrawMoney{amount: amount})
      when not is_integer(amount) or amount <= 0 do
    {:error, :invalid_amount}
  end

  def execute(%Account{} = account, %DepositMoney{})
      when account.status != "opened" do
    {:error, :account_not_available}
  end

  def execute(%Account{} = account, %WithdrawMoney{})
      when account.status != "opened" do
    {:error, :account_not_available}
  end

  def execute(%Account{balance: balance}, %WithdrawMoney{amount: amount})
      when balance < amount do
    {:error, :insufficient_balance}
  end

  def execute(%Account{account_id: nil}, %OpenAccount{} = command) do
    %AccountOpened{
      account_id: command.account_id,
      user_id: command.user_id,
      initial_balance: command.initial_balance
    }
  end

  def execute(%Account{}, %DepositMoney{} = command) do
    %MoneyDeposited{
      account_id: command.account_id,
      balance: command.balance
    }
  end

  def execute(%Account{}, %WithdrawMoney{} = command) do
    %MoneyWithdrawn{
      account_id: command.account_id,
      amount: command.amount
    }
  end

  def execute(%Account{}, %OpenAccount{}) do
    {:error, :account_already_opened}
  end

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
end
