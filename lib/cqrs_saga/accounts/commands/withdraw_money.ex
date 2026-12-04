defmodule CqrsSaga.Accounts.Commands.WithdrawMoney do
  @enforce_keys [:account_id, :amount]
  defstruct [:account_id, :amount, :transaction_id]
end
