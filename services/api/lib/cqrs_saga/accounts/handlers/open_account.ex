defmodule CqrsSaga.Accounts.Handlers.OpenAccount do
  @behaviour Commanded.Commands.Handler

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.OpenAccount
  alias CqrsSaga.Accounts.Events.AccountOpened

  @impl true
  def handle(%Account{account_id: nil}, %OpenAccount{initial_balance: balance})
      when not is_integer(balance) or balance < 0 do
    {:error, :invalid_initial_balance}
  end

  def handle(%Account{account_id: nil}, %OpenAccount{} = command) do
    %AccountOpened{
      account_id: command.account_id,
      user_id: command.user_id,
      initial_balance: command.initial_balance
    }
  end

  def handle(%Account{}, %OpenAccount{}) do
    {:error, :account_already_opened}
  end
end
