defmodule CqrsSaga.Accounts.Events.MoneyWithdrawn do
  @derive Jason.Encoder
  defstruct [:account_id, :amount]
end
