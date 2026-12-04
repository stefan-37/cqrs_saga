defmodule CqrsSaga.Accounts.Handlers.TransferMoney do
  alias CqrsSaga.Accounts.Events.MoneyTransferred
  alias CqrsSaga.Accounts.Commands.TransferMoney
  alias CqrsSaga.Accounts.Aggregates.Account
  @behaviour Commanded.Commands.Handler

  @impl true
  def handle(%Account{account_id: nil}, %TransferMoney{}) do
    {:error, :account_not_found}
  end

  def handle(%Account{}, %TransferMoney{to_account_id: nil}) do
    {:error, :invalid_receiver}
  end

  def handle(%Account{account_id: account_id}, %TransferMoney{from_account_id: sender_id})
      when account_id != sender_id do
    {:error, :invalid_sender}
  end

  def handle(%Account{}, %TransferMoney{from_account_id: sender, to_account_id: receiver})
      when sender == receiver do
    {:error, :invalid_transfer}
  end

  def handle(%Account{status: status}, %TransferMoney{})
      when status != "opened" do
    {:error, :account_not_available}
  end

  def handle(%Account{}, %TransferMoney{amount: amount})
      when not is_integer(amount) or amount <= 0 do
    {:error, :invalid_amount}
  end

  def handle(%Account{balance: balance}, %TransferMoney{amount: amount})
      when amount > balance do
    {:error, :insufficient_balance}
  end

  def handle(%Account{}, %TransferMoney{} = command) do
    %MoneyTransferred{
      from_account_id: command.from_account_id,
      to_account_id: command.to_account_id,
      amount: command.amount,
      transaction_id: command.transaction_id,
      webhook_url: command.webhook_url
    }
  end
end
