defmodule CqrsSaga.Accounts.Handlers.DepositMoney do
  @behaviour Commanded.Commands.Handler

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.DepositMoney
  alias CqrsSaga.Accounts.Events.MoneyDeposited

  @impl true
  def handle(%Account{account_id: nil}, %DepositMoney{}) do
    {:error, :account_not_found}
  end

  def handle(%Account{}, %DepositMoney{amount: amount})
      when not is_integer(amount) or amount <= 0 do
    {:error, :invalid_amount}
  end

  def handle(%Account{status: status}, %DepositMoney{})
      when status != "opened" do
    {:error, :account_not_available}
  end

  def handle(%Account{}, %DepositMoney{} = command) do
    %MoneyDeposited{
      account_id: command.account_id,
      amount: command.amount,
      transaction_id: command.transaction_id
    }
  end
end
