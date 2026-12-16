defmodule CqrsSaga.Accounts.Commands.TransferMoney do
  @enforce_keys [:from_account_id, :to_account_id, :amount, :transaction_id]
  defstruct [
    :from_account_id,
    :to_account_id,
    :amount,
    :transaction_id,
    :webhook_url,
    :idempotency_key
  ]
end
