defmodule CqrsSaga.Accounts.Events.TransferFailed do
  @derive Jason.Encoder
  defstruct [:transfer_id, :reason]
end
