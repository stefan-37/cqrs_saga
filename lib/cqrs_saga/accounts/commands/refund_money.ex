defmodule CqrsSaga.Accounts.Commands.RefundMoney do
  @enforce_keys [:account_id, :amount, :transaction_id]
  defstruct [:account_id, :amount, :transaction_id]
end
