defmodule CqrsSaga.Accounts.Commands.OpenAccount do
  @enforce_keys [:account_id, :user_id]
  defstruct [:account_id, :user_id, initial_balance: 0]
end
