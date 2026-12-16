defmodule CqrsSaga.Accounts.Events.MoneyTransferred do
  @derive Jason.Encoder
  defstruct [
    :from_account_id,
    :to_account_id,
    :amount,
    :transaction_id,
    :webhook_url,
    :idempotency_key
  ]
end
