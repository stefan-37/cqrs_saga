defmodule CqrsSaga.Accounts.Commands.DepositMoney do
  @enforce_keys [:account_id, :amount]
  defstruct [:account_id, :amount, :transaction_id]
end
