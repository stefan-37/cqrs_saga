defmodule CqrsSaga.Accounts.Handlers.WithdrawMoney do
  @behaviour Commanded.Commands.Handler

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.WithdrawMoney
  alias CqrsSaga.Accounts.Events.MoneyWithdrawn

  @impl true
  def handle(%Account{account_id: nil}, %WithdrawMoney{}) do
    {:error, :account_not_found}
  end

  def handle(%Account{}, %WithdrawMoney{amount: amount})
      when not is_integer(amount) or amount <= 0 do
    {:error, :invalid_amount}
  end

  def handle(%Account{status: status}, %WithdrawMoney{})
      when status != "opened" do
    {:error, :account_not_available}
  end

  def handle(%Account{balance: balance}, %WithdrawMoney{amount: amount})
      when balance < amount do
    {:error, :insufficient_balance}
  end

  def handle(%Account{}, %WithdrawMoney{} = command) do
    %MoneyWithdrawn{
      account_id: command.account_id,
      amount: command.amount,
      transaction_id: command.transaction_id
    }
  end
end
