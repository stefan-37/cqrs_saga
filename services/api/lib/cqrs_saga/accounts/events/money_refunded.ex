defmodule CqrsSaga.Accounts.Events.MoneyRefunded do
  @derive Jason.Encoder
  defstruct [:account_id, :amount, :transaction_id]
end
