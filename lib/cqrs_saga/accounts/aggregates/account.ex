defmodule CqrsSaga.Accounts.Aggregates.Account do
  defstruct [:account_id, :user_id, :balance, :status]

  alias CqrsSaga.Accounts.Events.AccountOpened
  alias __MODULE__, as: Account
  alias CqrsSaga.Accounts.Commands.OpenAccount

  def execute(%Account{account_id: nil}, %OpenAccount{initial_balance: balance})
      when not is_integer(balance) or balance < 0 do
    {:error, :invalid_initial_balance}
  end

  def execute(%Account{account_id: nil}, %OpenAccount{} = command) do
    %AccountOpened{
      account_id: command.account_id,
      user_id: command.user_id,
      initial_balance: command.initial_balance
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
end
