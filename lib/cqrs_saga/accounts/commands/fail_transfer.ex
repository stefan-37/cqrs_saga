defmodule CqrsSaga.Accounts.Commands.FailTransfer do
  @enforce_keys [:transfer_id, :reason]
  defstruct [:transfer_id, :reason]
end
