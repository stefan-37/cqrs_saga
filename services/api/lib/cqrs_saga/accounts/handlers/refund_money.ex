defmodule CqrsSaga.Accounts.Handlers.RefundMoney do
  alias CqrsSaga.Accounts.Events.MoneyRefunded
  alias CqrsSaga.Accounts.Commands.RefundMoney
  alias CqrsSaga.Accounts.Aggregates.Account
  @behaviour Commanded.Commands.Handler

  @impl true
  def handle(%Account{account_id: nil}, %RefundMoney{}) do
    {:error, :account_not_found}
  end

  def handle(%Account{}, %RefundMoney{amount: amount})
      when not is_integer(amount) or amount <= 0 do
    {:error, :invalid_balance}
  end

  def handle(%Account{}, %RefundMoney{} = command) do
    %MoneyRefunded{
      account_id: command.account_id,
      amount: command.amount,
      transaction_id: command.transaction_id
    }
  end
end
