defmodule CqrsSaga.Accounts.Handlers.TransferMoney do
  alias CqrsSaga.Accounts.Aggregates.Transfer
  alias CqrsSaga.Accounts.Events.MoneyTransferred
  alias CqrsSaga.Accounts.Commands.TransferMoney
  @behaviour Commanded.Commands.Handler

  @impl true
  def handle(%Transfer{}, %TransferMoney{to_account_id: nil}) do
    {:error, :invalid_receiver}
  end

  def handle(%Transfer{}, %TransferMoney{from_account_id: sender, to_account_id: receiver})
      when sender == receiver do
    {:error, :invalid_transfer}
  end

  def handle(%Transfer{}, %TransferMoney{amount: amount})
      when not is_integer(amount) or amount <= 0 do
    {:error, :invalid_amount}
  end

  def handle(%Transfer{}, %TransferMoney{} = command) do
    %MoneyTransferred{
      from_account_id: command.from_account_id,
      to_account_id: command.to_account_id,
      amount: command.amount,
      transaction_id: command.transaction_id,
      webhook_url: command.webhook_url,
      idempotency_key: command.idempotency_key
    }
  end
end
