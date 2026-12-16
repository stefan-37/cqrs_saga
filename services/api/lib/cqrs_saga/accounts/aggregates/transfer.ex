defmodule CqrsSaga.Accounts.Aggregates.Transfer do
  alias CqrsSaga.Accounts.Events.TransferFailed
  alias CqrsSaga.Accounts.Events.MoneyTransferred
  alias CqrsSaga.Accounts.Aggregates.Transfer

  defstruct [
    :from_account_id,
    :to_account_id,
    :amount,
    :transaction_id,
    :status,
    idempotency_key: nil
  ]

  def apply(%Transfer{} = transfer, %MoneyTransferred{} = event) do
    %Transfer{
      transfer
      | from_account_id: event.from_account_id,
        to_account_id: event.to_account_id,
        amount: event.amount,
        status: "initiated",
        transaction_id: event.transaction_id,
        idempotency_key: event.idempotency_key
    }
  end

  def apply(%Transfer{} = transfer, %TransferFailed{}) do
    %Transfer{
      transfer
      | status: "failed"
    }
  end
end
