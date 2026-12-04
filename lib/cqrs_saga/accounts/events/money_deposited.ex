defmodule CqrsSaga.Accounts.Events.MoneyDeposited do
  @derive Jason.Encoder
  defstruct [:account_id, :balance]
end
