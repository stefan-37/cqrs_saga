defmodule CqrsSaga.Accounts.Commands.DepositMoney do
  @enforce_keys [:account_id, :balance]
  defstruct [:account_id, :balance, :transaction_id]
end
