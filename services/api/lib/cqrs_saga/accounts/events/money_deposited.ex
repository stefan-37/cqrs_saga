defmodule CqrsSaga.Accounts.Events.MoneyDeposited do
  @derive {Jason.Encoder, except: [:balance]}
  defstruct [:account_id, :balance, :amount, :transaction_id]
end
